import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../widgets/glass_container.dart';
import '../widgets/radial_progress.dart';
import '../widgets/horizontal_calendar.dart';
import '../widgets/task_card.dart';
import '../widgets/app_drawer.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          // Background Gradient Orbs
          Positioned(
            top: -100,
            right: -100,
            child: _CircleGradient(color: const Color(0xFF6366F1).withValues(alpha: 0.15)),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: _CircleGradient(color: Colors.indigo.withValues(alpha: 0.1)),
          ),
          
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Good Morning,', style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
                                Text('Madhu Surya', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                              ],
                            ),
                            Builder(
                              builder: (context) => IconButton(
                                icon: const Icon(Icons.menu_rounded, size: 30),
                                onPressed: () => Scaffold.of(context).openDrawer(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        
                        // Dashboard Card
                        Consumer<TaskProvider>(
                          builder: (context, provider, _) => GlassContainer(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                RadialProgress(
                                  progress: provider.progress,
                                  color: const Color(0xFF6366F1),
                                  label: "Tasks",
                                ),
                                const SizedBox(width: 24),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Your daily plan',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${provider.completedCount}/${provider.totalCount} tasks completed today.',
                                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6), fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        const HorizontalCalendar(),
                        const SizedBox(height: 32),
                        
                        // Search & Sort Row
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                onChanged: (v) => context.read<TaskProvider>().setSearchQuery(v),
                                decoration: InputDecoration(
                                  hintText: 'Search tasks...',
                                  prefixIcon: const Icon(Icons.search, size: 20),
                                  filled: true,
                                  fillColor: (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black).withValues(alpha: 0.05),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: PopupMenuButton<String>(
                                icon: Icon(Icons.sort_rounded, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                                onSelected: (v) => context.read<TaskProvider>().setSortBy(v),
                                itemBuilder: (context) => [
                                  const PopupMenuItem(value: 'Date', child: Text('Sort by Date')),
                                  const PopupMenuItem(value: 'Priority', child: Text('Sort by Priority')),
                                  const PopupMenuItem(value: 'Completion', child: Text('Sort by Done')),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        
                            const _CategoryChips(),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    
                    // Task List
                    Consumer<TaskProvider>(
                      builder: (context, provider, _) {
                        final tasks = provider.tasks;
                        if (tasks.isEmpty) {
                          return SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Text('No tasks found for this view.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38))),
                            ),
                          );
                        }
                        return SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => TaskCard(task: tasks[index]),
                              childCount: tasks.length,
                            ),
                          ),
                        );
                      },
                    ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskSheet(context),
        backgroundColor: const Color(0xFF6366F1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add, size: 30, color: Colors.white),
      ),
    );
  }

  void _showAddTaskSheet(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context, listen: false);
    final titleController = TextEditingController();
    int? categoryId = provider.categories.first.id;
    String priority = 'Medium';
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => GlassContainer(
          height: MediaQuery.of(context).size.height * 0.75,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Create New Task', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                TextField(
                  controller: titleController,
                  autofocus: true,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    hintText: 'What needs to be done?',
                    border: InputBorder.none,
                  ),
                ),
                const Divider(color: Colors.white10),
                const SizedBox(height: 16),
                
                // Date Picker
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.calendar_today, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                  title: Text('Due Date', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
                  trailing: Text(
                    "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) setSheetState(() => selectedDate = picked);
                  },
                ),
                
                // Category Picker
                DropdownButtonFormField<int>(
                  initialValue: categoryId,
                  decoration: InputDecoration(labelText: 'Category', labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
                  items: provider.categories.map((c) => DropdownMenuItem(
                    value: c.id,
                    child: Row(
                      children: [
                        Icon(c.icon, size: 18, color: Color(c.color)),
                        const SizedBox(width: 10),
                        Text(c.name),
                      ],
                    ),
                  )).toList(),
                  onChanged: (v) => setSheetState(() => categoryId = v),
                ),
                const SizedBox(height: 16),

                // Priority Picker
                DropdownButtonFormField<String>(
                  initialValue: priority,
                  decoration: InputDecoration(labelText: 'Priority', labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
                  items: ['High', 'Medium', 'Low'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                  onChanged: (v) => setSheetState(() => priority = v!),
                ),
                
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      if (titleController.text.isNotEmpty) {
                        provider.addTask(Task(
                          title: titleController.text,
                          categoryId: categoryId,
                          priority: priority,
                          dueDate: selectedDate,
                        ));
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('SAVE TASK', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context);
    final cats = [{'id': null, 'name': 'All'}, ...provider.categories.map((e) => {'id': e.id, 'name': e.name})];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: cats.map((c) {
          final isSelected = provider.selectedCategoryId == c['id'];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(c['name'] as String),
              selected: isSelected,
              onSelected: (_) => provider.setCategoryId(c['id'] as int?),
              selectedColor: const Color(0xFF6366F1),
              labelStyle: TextStyle(color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
              backgroundColor: (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black).withValues(alpha: 0.05),
            ),
          );
        }).toList(),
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
        gradient: RadialGradient(
          colors: [color, Colors.transparent],
        ),
      ),
    );
  }
}
