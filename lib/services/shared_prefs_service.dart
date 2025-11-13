import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';
import 'task_service.dart';

class SharedPrefsService implements TaskService {
  static const _key = 'mytasks_tasks_json';
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  @override
  Future<List<Task>> loadTasks() async {
    final prefs = await _instance;
    final jsonStr = prefs.getString(_key);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      print('[SharedPrefsService] loadTasks json length: ${jsonStr.length}');
      final List<dynamic> list = json.decode(jsonStr);
      print('[SharedPrefsService] loadTasks parsed ${list.length} tasks');
      return list.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      print('[SharedPrefsService] loadTasks error: $e');
      return [];
    }
  }

  @override
  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await _instance;
    final jsonStr = json.encode(tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_key, jsonStr);
    print('[SharedPrefsService] saveTasks wrote ${jsonStr.length} bytes');
  }

  @override
  Future<Task> addTask(Task task) async {
    final tasks = await loadTasks();
    // Simular id incremental
    final nextId = (tasks.map((t) => t.id ?? 0).fold<int>(0, (a, b) => a > b ? a : b)) + 1;
    final newTask = Task(id: nextId, title: task.title, done: task.done);
    tasks.add(newTask);
    await saveTasks(tasks);
    return newTask;
  }

  @override
  Future<void> updateTask(Task task) async {
    final tasks = await loadTasks();
    final idx = tasks.indexWhere((t) => t.id == task.id);
    if (idx >= 0) {
      tasks[idx] = task;
      await saveTasks(tasks);
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    final tasks = await loadTasks();
    tasks.removeWhere((t) => t.id == id);
    await saveTasks(tasks);
  }
}
