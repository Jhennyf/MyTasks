import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/task_service.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskService service;
  List<Task> tasks = [];

  TaskViewModel({required this.service});

  Future<void> loadTasks() async {
    tasks = await service.loadTasks();
    notifyListeners();
  }

  Future<void> addTask(String title) async {
    if (title.trim().isEmpty) return;
    // Criar tarefa temporária para UI imediata
    final temp = Task(id: DateTime.now().microsecondsSinceEpoch * -1, title: title, done: false);
    tasks.add(temp);
    notifyListeners();

    try {
      final persisted = await service.addTask(Task(title: title, done: false));
      // Substituir temp pela versão persistida (com id correto)
      final idx = tasks.indexWhere((t) => t.id == temp.id);
      if (idx >= 0) {
        tasks[idx] = persisted;
        notifyListeners();
      }
    } catch (e) {
      // Em caso de erro, manter a tarefa temporária e logar
      print('[TaskViewModel] addTask error: $e');
    }
  }

  Future<void> toggleDone(Task task) async {
    // Atualização otimista
    final updated = Task(id: task.id, title: task.title, done: !task.done);
    final idx = tasks.indexWhere((t) => t.id == task.id);
    if (idx >= 0) {
      tasks[idx] = updated;
      notifyListeners();
    }
    try {
      await service.updateTask(updated);
    } catch (e) {
      // Reverter em caso de erro
      print('[TaskViewModel] toggleDone error: $e');
      final revertIdx = tasks.indexWhere((t) => t.id == task.id);
      if (revertIdx >= 0) {
        tasks[revertIdx] = task;
        notifyListeners();
      }
    }
  }

  Future<void> remove(Task task) async {
    // Remoção otimista
    final removedIdx = tasks.indexWhere((t) => t.id == task.id);
    Task? removed;
    if (removedIdx >= 0) {
      removed = tasks.removeAt(removedIdx);
      notifyListeners();
    }
    try {
      if (task.id != null) await service.deleteTask(task.id!);
    } catch (e) {
      // Re-adicionar em caso de erro
      print('[TaskViewModel] remove error: $e');
      if (removed != null) {
        tasks.insert(removedIdx >= 0 ? removedIdx : 0, removed);
        notifyListeners();
      }
    }
  }
}
