import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../services/api_service.dart';
import 'add_task_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  List<Task> _allTasks = [];
  List<Task> _filteredTasks = [];
  String _selectedUser = 'All';

  @override
  void initState() {
    super.initState();
    _loadAllTasks();
  }

  void _loadAllTasks() async {
    try {
      final tasks = await ApiService.fetchTasks('admin'); // admin sees all
      setState(() {
        _allTasks = tasks;
        _filteredTasks = tasks;
      });
    } catch (e) {
      print('❌ Error loading all tasks: $e');
    }
  }

  void _filterByUser(String username) {
    setState(() {
      _selectedUser = username;
      if (username == 'All') {
        _filteredTasks = _allTasks;
      } else {
        _filteredTasks = _allTasks.where((t) => t.createdBy == username).toList();
      }
    });
  }

  Set<String> _getAllUsernames() {
    return _allTasks.map((t) => t.createdBy ?? 'unknown').toSet();
  }

  Future<void> _deleteTask(int id) async {
    final success = await ApiService.deleteTask(id);
    if (success) {
      _loadAllTasks(); // refresh task list
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Task deleted")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to delete task")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final usernames = _getAllUsernames().toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        actions: [
          DropdownButton<String>(
            value: _selectedUser,
            underline: const SizedBox(),
            onChanged: (value) {
              if (value != null) _filterByUser(value);
            },
            items: [
              const DropdownMenuItem(value: 'All', child: Text("All Users")),
              ...usernames.map(
                (u) => DropdownMenuItem(value: u, child: Text(u)),
              ),
            ],
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: _filteredTasks.isEmpty
          ? const Center(child: Text("No tasks to display."))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _filteredTasks.length,
              itemBuilder: (context, index) {
                final task = _filteredTasks[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  elevation: 3,
                  child: ListTile(
                    title: Text(task.title),
                    subtitle: Text(
                      "By: ${task.createdBy ?? 'unknown'} | "
                      "Due: ${_formatDate(task.dueDate)} | "
                      "Category: ${task.category}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blueAccent),
                          onPressed: () async {
                            final updated = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddTaskScreen(
                                  existingTask: task,
                                  username: task.createdBy ?? 'admin',
                                ),
                              ),
                            );
                            if (updated == true) _loadAllTasks();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => _deleteTask(task.id!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  String _formatDate(String date) {
    try {
      return DateFormat.yMMMd().format(DateTime.parse(date));
    } catch (_) {
      return date;
    }
  }
}
