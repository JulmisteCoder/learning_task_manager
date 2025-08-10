import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/api_service.dart';
import '../widgets/task_card.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  List<Task> _reminderTasks = [];

  @override
  void initState() {
    super.initState();
    _loadReminderTasks();
  }

  void _loadReminderTasks() async {
    try {
      final tasks = await ApiService.fetchReminderTasks();
      setState(() {
        _reminderTasks = tasks;
      });
    } catch (e) {
      print("Failed to load reminder tasks: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reminder Tasks')),
      body: _reminderTasks.isEmpty
          ? const Center(child: Text("No reminders set."))
          : ListView.builder(
              itemCount: _reminderTasks.length,
              itemBuilder: (context, index) {
                return TaskCard(
                  task: _reminderTasks[index],
                  onToggle: null, // or handle if needed
                );
              },
            ),
    );
  }
}
