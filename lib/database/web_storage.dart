import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student.dart';
import '../models/task.dart';

class WebStorage {
  static const String _studentsKey = 'students';
  static const String _tasksKey = 'tasks';

  // Student Methods
  Future<int> insertStudent(Student student) async {
    List<Student> students = await getStudents();
    int newId = students.isNotEmpty ? students.map((s) => s.id!).reduce((a, b) => a > b ? a : b) + 1 : 1;
    student = Student(id: newId, name: student.name, age: student.age);
    students.add(student);
    await _saveStudents(students);
    return newId;
  }

  Future<List<Student>> getStudents() async {
    final prefs = await SharedPreferences.getInstance();
    String? studentsJson = prefs.getString(_studentsKey);
    if (studentsJson == null) return [];
    List<dynamic> studentsList = json.decode(studentsJson);
    return studentsList.map((json) => Student.fromMap(json)).toList();
  }

  Future<int> updateStudent(Student student) async {
    List<Student> students = await getStudents();
    int index = students.indexWhere((s) => s.id == student.id);
    if (index != -1) {
      students[index] = student;
      await _saveStudents(students);
      return 1;
    }
    return 0;
  }

  Future<int> deleteStudent(int id) async {
    List<Student> students = await getStudents();
    students.removeWhere((s) => s.id == id);
    await _saveStudents(students);
    return 1;
  }

  Future<void> _saveStudents(List<Student> students) async {
    final prefs = await SharedPreferences.getInstance();
    String studentsJson = json.encode(students.map((s) => s.toMap()).toList());
    await prefs.setString(_studentsKey, studentsJson);
  }

  // Task Methods
  Future<int> insertTask(Task task) async {
    List<Task> tasks = await getTasks();
    int newId = tasks.isNotEmpty ? tasks.map((t) => t.id!).reduce((a, b) => a > b ? a : b) + 1 : 1;
    task.id = newId;
    tasks.add(task);
    await _saveTasks(tasks);
    return newId;
  }

  Future<List<Task>> getTasks() async {
    final prefs = await SharedPreferences.getInstance();
    String? tasksJson = prefs.getString(_tasksKey);
    if (tasksJson == null) return [];
    List<dynamic> tasksList = json.decode(tasksJson);
    return tasksList.map((json) => Task.fromMap(json)).toList();
  }

  Future<int> updateTask(Task task) async {
    List<Task> tasks = await getTasks();
    int index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      tasks[index] = task;
      await _saveTasks(tasks);
      return 1;
    }
    return 0;
  }

  Future<int> deleteTask(int id) async {
    List<Task> tasks = await getTasks();
    tasks.removeWhere((t) => t.id == id);
    await _saveTasks(tasks);
    return 1;
  }

  Future<void> _saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    String tasksJson = json.encode(tasks.map((t) => t.toMap()).toList());
    await prefs.setString(_tasksKey, tasksJson);
  }
}
