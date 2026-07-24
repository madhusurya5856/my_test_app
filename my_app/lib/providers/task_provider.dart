import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/subtask_model.dart';
import '../models/category_model.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  List<Category> _categories = [];
  final Map<int, List<Subtask>> _subtasksMap = {};

  UserModel? _currentUser;
  int? _selectedCategoryId; // null matches 'All'
  DateTime? _selectedDate; // Filter tasks by specific due date
  String _searchQuery = '';
  String _sortBy = 'Date'; // Date, Priority, Completion
  bool _isLoading = false;

  // Getters
  bool get isLoading => _isLoading;
  UserModel? get currentUser => _currentUser;
  List<Category> get categories => _categories;
  int? get selectedCategoryId => _selectedCategoryId;
  DateTime? get selectedDate => _selectedDate;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;

  List<Task> get tasks {
    var filtered = _tasks;

    // Filter by Category
    if (_selectedCategoryId != null) {
      filtered = filtered.where((t) => t.categoryId == _selectedCategoryId).toList();
    }

    // Filter by Date
    if (_selectedDate != null) {
      filtered = filtered.where((t) {
        if (t.dueDate == null) return false;
        return t.dueDate!.year == _selectedDate!.year &&
               t.dueDate!.month == _selectedDate!.month &&
               t.dueDate!.day == _selectedDate!.day;
      }).toList();
    }

    // Search
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((t) =>
        t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        t.notes.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }

    // Sort
    if (_sortBy == 'Date') {
      filtered.sort((a, b) => (a.dueDate ?? DateTime(3000)).compareTo(b.dueDate ?? DateTime(3000)));
    } else if (_sortBy == 'Priority') {
      final pMap = {'High': 0, 'Medium': 1, 'Low': 2};
      filtered.sort((a, b) => pMap[a.priority]!.compareTo(pMap[b.priority]!));
    } else if (_sortBy == 'Completion') {
      filtered.sort((a, b) => (a.isCompleted ? 1 : 0).compareTo(b.isCompleted ? 1 : 0));
    }

    return filtered;
  }

  // Statistics
  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  double get progress => totalCount == 0 ? 0 : completedCount / totalCount;

  // Initialization
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    await NotificationService.instance.init();
    await fetchCategories();
    if (_currentUser != null) {
      await fetchTasks();
    }
    _isLoading = false;
    notifyListeners();
  }

  // Authentication Operations
  Future<bool> registerUser(String name, String email, String password, String phone) async {
    final existingUser = await DatabaseService.instance.getUser(email);
    if (existingUser != null) {
      return false; // User already exists
    }

    final user = UserModel(
      name: name,
      email: email,
      password: password,
      phone: phone,
    );
    await DatabaseService.instance.createUser(user);
    return true;
  }

  Future<bool> loginUser(String email, String password) async {
    final user = await DatabaseService.instance.getUser(email);
    if (user != null && user.password == password) {
      _currentUser = user;
      await fetchTasks();
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> checkEmailExists(String email) async {
    final user = await DatabaseService.instance.getUser(email);
    return user != null;
  }

  Future<bool> resetPassword(String email, String newPassword) async {
    final user = await DatabaseService.instance.getUser(email);
    if (user != null) {
      await DatabaseService.instance.updateUserPassword(email, newPassword);
      return true;
    }
    return false;
  }

  void logout() {
    _currentUser = null;
    _tasks.clear();
    _subtasksMap.clear();
    NotificationService.instance.cancelAllNotifications();
    notifyListeners();
  }

  Future<void> fetchCategories() async {
    _categories = await DatabaseService.instance.getCategories();
  }

  Future<void> fetchTasks() async {
    _tasks = await DatabaseService.instance.getTasks(_currentUser?.id);
    _subtasksMap.clear();
    for (var task in _tasks) {
      if (task.id != null) {
        _subtasksMap[task.id!] = await DatabaseService.instance.getSubtasks(task.id!);
      }
    }
    notifyListeners();
  }

  // Task Operations
  Future<void> addTask(Task task) async {
    // Generate intelligent AI suggestion (mocked local NLP)
    String mockPriority = task.priority;
    if (task.priority == 'Medium') {
      final t = task.title.toLowerCase();
      if (t.contains('urgent') || t.contains('now') || t.contains('deadline') || t.contains('exam')) {
        mockPriority = 'High';
      } else if (t.contains('relax') || t.contains('someday') || t.contains('whenever')) {
        mockPriority = 'Low';
      }
    }

    final finalTask = task.copyWith(priority: mockPriority);
    final taskId = await DatabaseService.instance.createTask(finalTask, _currentUser?.id);

    // Schedule alarm alert if task has a future due date
    if (finalTask.dueDate != null && finalTask.dueDate!.isAfter(DateTime.now())) {
      await NotificationService.instance.scheduleNotification(
        id: taskId,
        title: 'Task Due Reminder',
        body: 'Alert: your task "${finalTask.title}" is due now!',
        scheduledDate: finalTask.dueDate!,
      );
    }

    await fetchTasks();
  }

  Future<void> updateTask(Task task) async {
    await DatabaseService.instance.updateTask(task);

    // Refresh reminder status: cancel and reschedule if needed
    if (task.id != null) {
      await NotificationService.instance.cancelNotification(task.id!);
      if (task.dueDate != null && !task.isCompleted && task.dueDate!.isAfter(DateTime.now())) {
        await NotificationService.instance.scheduleNotification(
          id: task.id!,
          title: 'Task Due Reminder',
          body: 'Alert: your task "${task.title}" is due now!',
          scheduledDate: task.dueDate!,
        );
      }
    }

    await fetchTasks();
  }

  Future<void> toggleTask(Task task) async {
    final updated = task.copyWith(isCompleted: !task.isCompleted);
    await updateTask(updated);
  }

  Future<void> deleteTask(int id) async {
    await DatabaseService.instance.deleteTask(id);
    await NotificationService.instance.cancelNotification(id);
    await fetchTasks();
  }

  Future<void> clearAll() async {
    await DatabaseService.instance.deleteAllTasks(_currentUser?.id);
    await NotificationService.instance.cancelAllNotifications();
    await fetchTasks();
  }

  // Subtask Operations
  List<Subtask> getSubtasks(int taskId) => _subtasksMap[taskId] ?? [];

  Future<void> addSubtask(Subtask subtask) async {
    await DatabaseService.instance.createSubtask(subtask);
    await fetchTasks();
  }

  Future<void> toggleSubtask(Subtask subtask) async {
    final updated = subtask.copyWith(isCompleted: !subtask.isCompleted);
    await DatabaseService.instance.updateSubtask(updated);
    await fetchTasks();
  }

  // Filters & State
  void setCategoryId(int? id) {
    _selectedCategoryId = id;
    notifyListeners();
  }

  void setSelectedDate(DateTime? date) {
    if (_selectedDate != null && date != null &&
        _selectedDate!.year == date.year &&
        _selectedDate!.month == date.month &&
        _selectedDate!.day == date.day) {
      _selectedDate = null;
    } else {
      _selectedDate = date;
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortBy(String sort) {
    _sortBy = sort;
    notifyListeners();
  }
}
