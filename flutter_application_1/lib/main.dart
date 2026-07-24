import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

// --- MODELS ---
class Task {
  final int? id;
  final String title;
  final String category;
  final String priority;
  bool isCompleted;

  Task({this.id, required this.title, required this.category, required this.priority, this.isCompleted = false});

  Map<String, dynamic> toMap() {
    return {'id': id, 'title': title, 'category': category, 'priority': priority, 'isCompleted': isCompleted ? 1 : 0};
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(id: map['id'], title: map['title'], category: map['category'], priority: map['priority'], isCompleted: map['isCompleted'] == 1);
  }

  Task copyWith({int? id, String? title, String? category, String? priority, bool? isCompleted}) {
    return Task(id: id ?? this.id, title: title ?? this.title, category: category ?? this.category, priority: priority ?? this.priority, isCompleted: isCompleted ?? this.isCompleted);
  }
}

// --- SERVICES ---
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tasks.db');
    return _database!;
  }
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    return await openDatabase(p.join(dbPath, filePath), version: 1, onCreate: (db, v) async {
      await db.execute('CREATE TABLE tasks (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, category TEXT NOT NULL, priority TEXT NOT NULL, isCompleted INTEGER NOT NULL)');
    });
  }
  Future<int> create(Task task) async => (await database).insert('tasks', task.toMap());
  Future<List<Task>> readAllTasks() async => (await (await database).query('tasks', orderBy: 'id DESC')).map((json) => Task.fromMap(json)).toList();
  Future<int> update(Task task) async => (await database).update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  Future<int> delete(int id) async => (await database).delete('tasks', where: 'id = ?', whereArgs: [id]);
}

// --- PROVIDERS ---
class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  String _selectedCategory = 'All';
  List<Task> get tasks => _selectedCategory == 'All' ? _tasks : _tasks.where((t) => t.category == _selectedCategory).toList();
  String get selectedCategory => _selectedCategory;
  Future<void> fetchTasks() async { _tasks = await DatabaseHelper.instance.readAllTasks(); notifyListeners(); }
  Future<void> addTask(String title, String category) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newTask = Task(title: title, category: category, priority: title.toLowerCase().contains('urgent') ? 'High' : 'Medium');
    await DatabaseHelper.instance.create(newTask);
    await fetchTasks();
  }
  Future<void> toggleTask(Task task) async { await DatabaseHelper.instance.update(task.copyWith(isCompleted: !task.isCompleted)); await fetchTasks(); }
  Future<void> deleteTask(int id) async { await DatabaseHelper.instance.delete(id); await fetchTasks(); }
  void setCategory(String category) { _selectedCategory = category; notifyListeners(); }
}

// --- MAIN APP ---
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TaskProvider()..fetchTasks(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskFlow Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF6366F1),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: const ColorScheme.dark(primary: Color(0xFF6366F1), secondary: Color(0xFF818CF8)),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController(text: 'madhusurya5856@gmail.com');
  final _passwordController = TextEditingController();

  void _handleLogin() {
    // DEMO PASSWORD: 123456
    // Or just click login to bypass (as per request to remove/give password)
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF6366F1), Color(0xFF0F172A)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_person_rounded, size: 100, color: Colors.white),
                const SizedBox(height: 32),
                const Text('Welcome Back', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 8),
                const Text('Please sign in to continue', style: TextStyle(fontSize: 16, color: Colors.white70)),
                const SizedBox(height: 48),
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.email_outlined),
                    hintText: 'Email',
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.1),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline),
                    hintText: 'Password (Demo: 123456)',
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.1),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF0F172A),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('LOGIN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(top: -100, right: -100, child: _CircleGradient(color: const Color(0xFF6366F1).withValues(alpha: 0.2))),
          Positioned(bottom: -50, left: -100, child: _CircleGradient(color: Colors.indigo.withValues(alpha: 0.1))),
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
              TextField(controller: titleController, decoration: const InputDecoration(hintText: 'Task Title')),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: category,
                items: ['College', 'Freelance', 'Personal'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) { if (v != null) category = v; },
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
            child: ChoiceChip(label: Text(c), selected: isSelected, onSelected: (_) => context.read<TaskProvider>().setCategory(c)),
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
            Checkbox(value: task.isCompleted, onChanged: (_) => context.read<TaskProvider>().toggleTask(task)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title, style: TextStyle(fontSize: 18, decoration: task.isCompleted ? TextDecoration.lineThrough : null, color: task.isCompleted ? Colors.white38 : Colors.white)),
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
    Color color = priority == 'High' ? Colors.redAccent : (priority == 'Medium' ? Colors.orangeAccent : Colors.green);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: 0.5))),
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
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white.withValues(alpha: 0.1))),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(padding: padding, color: Colors.white.withValues(alpha: 0.05), child: child),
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
    return Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color, Colors.transparent])));
  }
}
