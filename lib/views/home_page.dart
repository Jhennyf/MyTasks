import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/shared_prefs_service.dart';
import '../services/file_service.dart';
import '../services/sqlite_service.dart';
import '../viewmodels/task_view_model.dart';
import '../widgets/task_list.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('MyTasks'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary.withAlpha(242),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const TabBar(
                  indicatorPadding: EdgeInsets.all(6),
                  tabs: [
                    Tab(text: 'SharedPrefs'),
                    Tab(text: 'File'),
                    Tab(text: 'SQLite'),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: Container(
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.symmetric(vertical: 24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              margin: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: TabBarView(children: [
                  _buildTab(context, SharedPrefsService()),
                  _buildTab(context, FileService()),
                  _buildTab(context, SqliteService()),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTab(BuildContext context, dynamic service) {
    // Cada aba tem seu próprio provider/ViewModel
    return ChangeNotifierProvider(
      create: (_) => TaskViewModel(service: service)..loadTasks(),
      child: const _TabBody(),
    );
  }
}

class _TabBody extends StatefulWidget {
  const _TabBody({Key? key}) : super(key: key);

  @override
  State<_TabBody> createState() => _TabBodyState();
}

class _TabBodyState extends State<_TabBody> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<TaskViewModel>(context, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
                  ),
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Adicionar nova tarefa',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(fontSize: 18),
                    onSubmitted: (v) => _add(vm),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () => _add(vm),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14)),
                child: const Icon(Icons.add, size: 26),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Expanded(child: TaskList()),
      ],
    );
  }

  void _add(TaskViewModel vm) {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    vm.addTask(text);
    _controller.clear();
  }
}
