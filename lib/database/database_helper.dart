import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'database_factory.dart';
import 'web_storage.dart';
import '../models/student.dart';
import '../models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String path = join(await getDatabasesPath(), 'student_database.db');

    return await databaseFactoryImpl.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 4,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        age INTEGER
      )
    ''');
    await db.execute('''
      CREATE TABLE tasks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        isCompleted INTEGER,
        deadline TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE students RENAME TO students_old;
      ''');

      await db.execute('''
        CREATE TABLE students(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          age INTEGER
        )
      ''');

      await db.execute('''
        INSERT INTO students (id, name, age)
        SELECT id, name, age FROM students_old;
      ''');

      await db.execute('DROP TABLE students_old');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE tasks(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT,
          isCompleted INTEGER
        )
      ''');
    }
    if (oldVersion < 4) {
      // Check if table exists first to avoid errors if onCreate already ran version 4 logic
      var tableInfo = await db.rawQuery("PRAGMA table_info(tasks)");
      bool hasDeadline = tableInfo.any((column) => column['name'] == 'deadline');
      
      if (!hasDeadline) {
        await db.execute('ALTER TABLE tasks ADD COLUMN deadline TEXT');
      }
    }
  }

  // Student Methods
  Future<int> insertStudent(Student student) async {
    if (kIsWeb) {
      return await WebStorage().insertStudent(student);
    }
    Database db = await database;
    return await db.insert('students', student.toMap());
  }

  Future<List<Student>> getStudents() async {
    if (kIsWeb) {
      return await WebStorage().getStudents();
    }
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('students');
    return List.generate(maps.length, (i) {
      return Student.fromMap(maps[i]);
    });
  }

  Future<int> updateStudent(Student student) async {
    if (kIsWeb) {
      return await WebStorage().updateStudent(student);
    }
    Database db = await database;
    return await db.update(
      'students',
      student.toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    if (kIsWeb) {
      return await WebStorage().deleteStudent(id);
    }
    Database db = await database;
    return await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  // Task Methods
  Future<int> insertTask(Task task) async {
    if (kIsWeb) {
      return await WebStorage().insertTask(task);
    }
    Database db = await database;
    return await db.insert('tasks', task.toMap());
  }

  Future<List<Task>> getTasks() async {
    if (kIsWeb) {
      return await WebStorage().getTasks();
    }
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('tasks');
    return List.generate(maps.length, (i) {
      return Task.fromMap(maps[i]);
    });
  }

  Future<int> updateTask(Task task) async {
    if (kIsWeb) {
      return await WebStorage().updateTask(task);
    }
    Database db = await database;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    if (kIsWeb) {
      return await WebStorage().deleteTask(id);
    }
    Database db = await database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
