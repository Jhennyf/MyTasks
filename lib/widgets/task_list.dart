import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/task_view_model.dart';

class TaskList extends StatelessWidget {
  const TaskList({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskViewModel>(builder: (context, vm, _) {
      final tasks = vm.tasks;
      if (tasks.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.list_alt, size: 48, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 10),
                Text('Nenhuma tarefa', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
        );
      }
      return ListView.separated(
        itemCount: tasks.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final t = tasks[index];
          return ListTile(
            leading: Container(
              decoration: BoxDecoration(
                color: t.done ? Theme.of(context).colorScheme.primary.withAlpha(38) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Checkbox(
                value: t.done,
                onChanged: (_) => vm.toggleDone(t),
                activeColor: Theme.of(context).colorScheme.primary,
              ),
            ),
            title: Text(
              t.title,
              style: TextStyle(
                fontSize: 18,
                decoration: t.done ? TextDecoration.lineThrough : null,
                color: t.done ? Colors.grey : Colors.black87,
              ),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => vm.remove(t),
            ),
          );
        },
      );
    });
  }
}
