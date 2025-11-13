import 'dart:async';
import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/task.dart';
import 'task_service.dart';

class SqliteService implements TaskService {
  static const _dbName = 'mytasks.db';
  static const _table = 'tasks';

  sqflite.Database? _db;

  Future<sqflite.Database> get _database async {
    if (_db != null) return _db!;

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      // Initialize FFI for desktop
      sqfliteFfiInit();
      sqflite.databaseFactory = databaseFactoryFfi;
    }

    final databasesPath = await sqflite.getDatabasesPath();
    final path = join(databasesPath, _dbName);
    print('[SqliteService] database path: $path');
    _db = await sqflite.openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE $_table (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          done INTEGER NOT NULL
        )
      ''');
    });
    return _db!;
  }

  @override
  Future<Task> addTask(Task task) async {
    final db = await _database;
    final id = await db.insert(_table, task.toJson());
    print('[SqliteService] addTask id=$id title=${task.title}');
    return Task(id: id, title: task.title, done: task.done);
  }

  @override
  Future<void> deleteTask(int id) async {
    final db = await _database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
    print('[SqliteService] deleteTask id=$id');
  }

  @override
  Future<List<Task>> loadTasks() async {
    final db = await _database;
    final rows = await db.query(_table, orderBy: 'id ASC');
    print('[SqliteService] loadTasks returned ${rows.length} rows');
    return rows.map((r) => Task.fromJson(r)).toList();
  }

  @override
  Future<void> saveTasks(List<Task> tasks) async {
    final db = await _database;
    final batch = db.batch();
    await db.delete(_table);
    for (var t in tasks) {
      batch.insert(_table, t.toJson());
    }
    await batch.commit(noResult: true);
    print('[SqliteService] saveTasks committed ${tasks.length} tasks');
  }

  @override
  Future<void> updateTask(Task task) async {
    final db = await _database;
    await db.update(_table, task.toJson(), where: 'id = ?', whereArgs: [task.id]);
  }
}
