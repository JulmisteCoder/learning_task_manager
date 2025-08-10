import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/api_service.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  String _currentUsername = ''; // ← add this

  List<Task> get tasks => _tasks;

  Future<void> loadTasks(String username) async {
    try {
      _currentUsername = username; // ← store it
      final fetchedTasks = await ApiService.fetchTasks(username);
      _tasks = fetchedTasks;
      notifyListeners();
    } catch (e) {
      print("❌ Failed to load tasks: $e");
    }
  }

  Future<void> toggleTask(Task task) async {
    final newStatus = !task.isCompleted;
    final success = await ApiService.markTaskCompleted(task.id!, newStatus);

    if (success) {
      await loadTasks(_currentUsername); // ← reuse stored username
    } else {
      print('❌ Failed to update task in backend');
    }
  }

  /// Delete a task by ID
  Future<void> deleteTask(int id) async {
    final success = await ApiService.deleteTask(id);
    if (success) {
      _tasks.removeWhere((task) => task.id == id);
      notifyListeners();
    } else {
      print("❌ Could not delete task with id $id from backend.");
    }
  }

  /// Update an existing task
  Future<void> updateTask(int id, Task updatedTask) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      notifyListeners();
    }
  }
}
