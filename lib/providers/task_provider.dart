import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../models/task.dart';
import 'dart:math';

final taskProvider = StateNotifierProvider<TaskNotifier, List<Task>>((ref) {
  return TaskNotifier();
});

class TaskNotifier extends StateNotifier<List<Task>> {
  TaskNotifier() : super([]) {
    loadTasks();
  }

  late Box<Task> _box;

  Future<void> loadTasks() async {
    _box = Hive.box<Task>('tasksBox');
    state = _box.values.toList();
  }

  Future<void> addTask(Task task) async {
    await Future.delayed(const Duration(seconds: 2)); // required delay
    await _box.put(task.id, task);
    state = _box.values.toList();
  }

  Future<void> updateTask(Task task) async {
    await Future.delayed(const Duration(seconds: 2));
    await _box.put(task.id, task);
    state = _box.values.toList();
  }

  Future<void> deleteTask(String id) async {
    // ✅ Delete the task first
    await _box.delete(id);

    // ✅ Fix: Remove dependency references from other tasks
    final tasks = _box.values.toList();

    for (var task in tasks) {
      if (task.blockedByTaskId == id) {
        task.blockedByTaskId = null;
        await _box.put(task.id, task);
      }
    }

    // ✅ Refresh state
    state = _box.values.toList();
  }
}

// ✅ Slight improvement: more unique IDs (optional but better)
String generateId() {
  return "${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}";
}