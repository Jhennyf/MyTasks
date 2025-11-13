import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/task.dart';
import 'task_service.dart';

class FileService implements TaskService {
  final String fileName;

  FileService({this.fileName = 'tasks.json'});

  Future<File> get _localFile async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    // Debug: print file path
    print('[FileService] local file path: ${file.path}');
    return file;
  }

  @override
  Future<List<Task>> loadTasks() async {
    try {
      final f = await _localFile;
      if (!await f.exists()) return [];
      final contents = await f.readAsString();
      if (contents.isEmpty) return [];
      print('[FileService] loadTasks read ${contents.length} bytes');
      final List<dynamic> list = json.decode(contents);
      print('[FileService] loadTasks parsed ${list.length} tasks');
      return list.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      print('[FileService] loadTasks error: $e');
      return [];
    }
  }

  @override
  Future<void> saveTasks(List<Task> tasks) async {
    final f = await _localFile;
    final encoded = json.encode(tasks.map((t) => t.toJson()).toList());
    await f.writeAsString(encoded);
    print('[FileService] saveTasks wrote ${encoded.length} bytes to ${f.path}');
    // Também gravar uma cópia de debug no diretório do projeto para facilitar inspeção
    try {
      // Escrever cópia de debug em um caminho absoluto dentro do projeto
      final debugPath = 'C:/Users/jhenn/OneDrive/Documentos/OrganizadorTarefas/MyTasks/tasks_debug.json';
      final debugFile = File(debugPath);
      await debugFile.writeAsString(encoded);
      print('[FileService] saveTasks also wrote debug copy to ${debugFile.path}');
    } catch (e) {
      print('[FileService] saveTasks debug write error: $e');
    }
  }

  @override
  Future<Task> addTask(Task task) async {
    final tasks = await loadTasks();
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
