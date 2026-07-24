import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/database_helper.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  String _selectedCategory = 'All';

  List<Task> get tasks {
    if (_selectedCategory == 'All') return _tasks;
    return _tasks.where((t) => t.category == _selectedCategory).toList();
  }

  String get selectedCategory => _selectedCategory;

  Future<void> fetchTasks() async {
    _tasks = await DatabaseHelper.instance.readAllTasks();
    notifyListeners();
  }

  Future<void> addTask(String title, String category) async {
    // Mock AI Priority Assignment Logic
    await Future.delayed(const Duration(milliseconds: 800));
    String priority = _generateAiPriority(title);
    
    final newTask = Task(
      title: title,
      category: category,
      priority: priority,
    );
    await DatabaseHelper.instance.create(newTask);
    await fetchTasks();
  }

  String _generateAiPriority(String text) {
    final t = text.toLowerCase();
    if (t.contains('urgent') || t.contains('deadline') || t.contains('exam')) return 'High';
    if (t.contains('meeting') || t.contains('call') || t.contains('fix')) return 'Medium';
    return 'Low';
  }

  Future<void> toggleTask(Task task) async {
    final updated = task.copyWith(isCompleted: !task.isCompleted);
    await DatabaseHelper.instance.update(updated);
    await fetchTasks();
  }

  Future<void> deleteTask(int id) async {
    await DatabaseHelper.instance.delete(id);
    await fetchTasks();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
}
