import 'dart:async';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'app_strings.dart';

class Task {
  int? id;
  String title;
  String description;
  DateTime dateTime;
  String status;
  String category;
  String priority;
  bool reminderEnabled;
  String userName;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    this.status = 'pending',
    this.category = 'general',
    this.priority = 'medium',
    this.reminderEnabled = true,
    required this.userName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'status': status,
      'category': AppStrings('en').categoryLabelToKey(category).toLowerCase(),
      'priority': priority,
      'reminderEnabled': reminderEnabled ? 1 : 0,
      'userName': userName,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    final storedCategory = (map['category'] ?? 'general') as String;
    final normalizedCategory = AppStrings('en')
        .categoryLabelToKey(storedCategory)
        .toLowerCase();

    return Task(
      id: map['id'] as int?,
      title: (map['title'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      dateTime: DateTime.parse(map['dateTime'] as String),
      status: (map['status'] ?? 'pending') as String,
      category: normalizedCategory,
      priority: (map['priority'] ?? 'medium') as String,
      reminderEnabled: ((map['reminderEnabled'] ?? 1) as int) == 1,
      userName: (map['userName'] ?? '') as String,
    );
  }
}

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'tasks.db');

    return openDatabase(
      path,
      version: 5,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        dateTime TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        category TEXT NOT NULL DEFAULT 'General',
        priority TEXT NOT NULL DEFAULT 'medium',
        reminderEnabled INTEGER NOT NULL DEFAULT 1,
        userName TEXT NOT NULL DEFAULT ''
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE tasks ADD COLUMN status TEXT NOT NULL DEFAULT 'pending'",
      );
      await db.execute(
        "ALTER TABLE tasks ADD COLUMN category TEXT NOT NULL DEFAULT 'General'",
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        "ALTER TABLE tasks ADD COLUMN priority TEXT NOT NULL DEFAULT 'medium'",
      );
    }
    if (oldVersion < 4) {
      await db.execute(
        "ALTER TABLE tasks ADD COLUMN reminderEnabled INTEGER NOT NULL DEFAULT 1",
      );
    }
    if (oldVersion < 5) {
      await db.execute(
        "ALTER TABLE tasks ADD COLUMN userName TEXT NOT NULL DEFAULT ''",
      );
    }
  }

  Future<int> insertTask(Task task) async {
    final db = await database;
    return db.insert('tasks', task.toMap());
  }

  Future<List<Task>> getTasks({String? userName}) async {
    final db = await database;
    final maps = await db.query(
      'tasks',
      where: userName != null ? 'userName = ?' : null,
      whereArgs: userName != null ? [userName] : null,
      orderBy: 'dateTime ASC',
    );
    return List.generate(maps.length, (index) => Task.fromMap(maps[index]));
  }

  Future<int> updateTask(Task task) async {
    final db = await database;
    return db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAllTasks() async {
    final db = await database;
    return db.delete('tasks');
  }
}
