import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import './providers/task_provider.dart';
import './models/task.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TaskProvider()..fetchTasks(),
      child: const TaskFlowApp(),
    ),
  );
}

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaskFlow Pro',
      theme: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF6366F1),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6366F1),
          secondary: Color(0xFF818CF8),
        ),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient Orbs
          Positioned(
            top: -100,
            right: -100,
            child: _CircleGradient(color: const Color(0xFF6366F1).withValues(alpha: 0.2)),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: _CircleGradient(color: Colors.indigo.withValues(alpha: 0.1)),
          ),
          
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Hello, Genius', style: TextStyle(fontSize: 16, color: Colors.white70)),
                  const Text('Your Tasks', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  const CategoryFilters(),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Consumer<TaskProvider>(
                      builder: (context, provider, _) => provider.tasks.isEmpty
                          ? const Center(child: Text('No tasks found. Try adding one!'))
                          : ListView.builder(
                              itemCount: provider.tasks.length,
                              itemBuilder: (context, index) => TaskCard(task: provider.tasks[index]),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddTaskSheet(BuildContext context) {
    final titleController = TextEditingController();
    String category = 'Personal';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassContainer(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text('Smart Add Task', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(hintText: 'Task Title (e.g., Study for Math Exam)'),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: category,
                items: ['College', 'Freelance', 'Personal']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) category = v;
                },
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.isNotEmpty) {
                    context.read<TaskProvider>().addTask(titleController.text, category);
                    Navigator.pop(context);
                  }
                },
                child: const Text('Add Task with AI'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryFilters extends StatelessWidget {
  const CategoryFilters({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = ['All', 'College', 'Freelance', 'Personal'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((c) {
          final isSelected = context.watch<TaskProvider>().selectedCategory == c;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(c),
              selected: isSelected,
              onSelected: (_) => context.read<TaskProvider>().setCategory(c),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  final Task task;
  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.id.toString()),
      onDismissed: (_) => context.read<TaskProvider>().deleteTask(task.id!),
      child: GlassContainer(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Checkbox(
              value: task.isCompleted,
              onChanged: (_) => context.read<TaskProvider>().toggleTask(task),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 18,
                      decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                      color: task.isCompleted ? Colors.white38 : Colors.white,
                    ),
                  ),
                  Text(task.category, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                ],
              ),
            ),
            _PriorityBadge(priority: task.priority),
          ],
        ),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  final String priority;
  const _PriorityBadge({required this.priority});

  @override
  Widget build(BuildContext context) {
    Color color = Colors.green;
    if (priority == 'High') color = Colors.redAccent;
    if (priority == 'Medium') color = Colors.orangeAccent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(priority, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double? height;
  final EdgeInsets? padding;
  final EdgeInsets? margin;

  const GlassContainer({super.key, required this.child, this.height, this.padding, this.margin});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: padding,
            color: Colors.white.withValues(alpha: 0.05),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _CircleGradient extends StatelessWidget {
  final Color color;
  const _CircleGradient({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }
}
