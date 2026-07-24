import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task_model.dart';
import '../models/subtask_model.dart';
import '../models/category_model.dart';
import '../models/user_model.dart';
import 'package:flutter/material.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('taskflow_v2.db'); // Incremented DB name to fresh start to avoid schema mismatch
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        phone TEXT,
        avatarUrl TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE NOT NULL,
        color INTEGER NOT NULL,
        iconCode INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        title TEXT NOT NULL,
        notes TEXT DEFAULT '',
        category_id INTEGER,
        priority TEXT NOT NULL,
        dueDate TEXT,
        isCompleted INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE subtasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        isCompleted INTEGER NOT NULL,
        FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE CASCADE
      )
    ''');

    // Pre-populate default categories
    await db.insert('categories', {'name': 'Personal', 'color': Colors.blue.toARGB32(), 'iconCode': Icons.person.codePoint});
    await db.insert('categories', {'name': 'College', 'color': Colors.green.toARGB32(), 'iconCode': Icons.school.codePoint});
    await db.insert('categories', {'name': 'Freelance', 'color': Colors.orange.toARGB32(), 'iconCode': Icons.work.codePoint});
  }

  // --- User CRUD ---
  Future<int> createUser(UserModel user) async {
    final db = await instance.database;
    return await db.insert('users', user.toMap());
  }

  Future<UserModel?> getUser(String email) async {
    final db = await instance.database;
    final maps = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<int> updateUserPassword(String email, String newPassword) async {
    final db = await instance.database;
    return await db.update('users', {'password': newPassword}, where: 'email = ?', whereArgs: [email]);
  }

  // --- Task CRUD (User-Scoped) ---
  Future<int> createTask(Task task, int? userId) async {
    final db = await instance.database;
    final map = task.toMap();
    map['user_id'] = userId;
    return await db.insert('tasks', map);
  }

  Future<List<Task>> getTasks(int? userId) async {
    final db = await instance.database;
    final taskMaps = await db.query(
      'tasks',
      where: 'user_id = ? OR user_id IS NULL',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
    return taskMaps.map((json) => Task.fromMap(json)).toList();
  }

  Future<int> updateTask(Task task) async {
    final db = await instance.database;
    return db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

  Future<int> deleteTask(int id) async {
    final db = await instance.database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAllTasks(int? userId) async {
    final db = await instance.database;
    return await db.delete('tasks', where: 'user_id = ?', whereArgs: [userId]);
  }

  // --- Subtask CRUD ---
  Future<int> createSubtask(Subtask subtask) async {
    final db = await instance.database;
    return await db.insert('subtasks', subtask.toMap());
  }

  Future<List<Subtask>> getSubtasks(int taskId) async {
    final db = await instance.database;
    final result = await db.query('subtasks', where: 'task_id = ?', whereArgs: [taskId]);
    return result.map((m) => Subtask.fromMap(m)).toList();
  }

  Future<int> updateSubtask(Subtask subtask) async {
    final db = await instance.database;
    return await db.update('subtasks', subtask.toMap(), where: 'id = ?', whereArgs: [subtask.id]);
  }

  Future<int> deleteSubtask(int id) async {
    final db = await instance.database;
    return await db.delete('subtasks', where: 'id = ?', whereArgs: [id]);
  }

  // --- Category CRUD ---
  Future<List<Category>> getCategories() async {
    final db = await instance.database;
    final result = await db.query('categories');
    return result.map((m) => Category.fromMap(m)).toList();
  }
}
