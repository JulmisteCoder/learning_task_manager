import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../screens/add_task_screen.dart';
import '../models/task.dart';
import '../services/api_service.dart';
import '../widgets/animations.dart';

class TaskScreen extends StatefulWidget {
  final VoidCallback onBack;
  final String username;

  const TaskScreen({super.key, required this.onBack, required this.username});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  void loadTasks() async {
    try {
      final tasks = await ApiService.fetchTasks(widget.username);
      setState(() {
        _tasks = tasks;
      });
    } catch (e) {
      print("Error loading tasks: $e");
    }
  }

  void _toggleTaskCompletion(int index) async {
    final task = _tasks[index];
    final now = DateTime.now();
    final dueDate = DateTime.tryParse(task.dueDate);

    if (dueDate != null &&
        dueDate.isBefore(DateTime(now.year, now.month, now.day))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⛔ You cannot complete a missed task.')),
      );
      return;
    }

    final newStatus = !task.isCompleted;
    final success = await ApiService.markTaskCompleted(task.id!, newStatus);

    if (success) {
      setState(() {
        _tasks[index] = Task(
          id: task.id,
          title: task.title,
          description: task.description,
          dueDate: task.dueDate,
          dueTime: task.dueTime,
          isCompleted: newStatus,
          reminder: task.reminder,
          priority: task.priority,
          category: task.category,
        );
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Failed to update task status')),
      );
    }
  }

  Future<void> _deleteTask(int id) async {
    final success = await ApiService.deleteTask(id);
    if (success) {
      setState(() {
        _tasks.removeWhere((task) => task.id == id);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete task')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF151C3C),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: widget.onBack,
          ),
          title: const Text(
            'Tasks',
            style: TextStyle(
              fontFamily: 'Roboto',
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w300,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              color: Colors.white,
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddTaskScreen(username: widget.username),
                  ),
                );

                if (result == true) {
                  loadTasks(); // Reload all tasks
                }
              },
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48.0),
            child: Container(
              color: Colors.white,
              child: const TabBar(
                indicator: UnderlineTabIndicator(
                  borderSide: BorderSide(width: 2.5, color: Color(0xFF151C3C)),
                  insets: EdgeInsets.symmetric(horizontal: 24),
                ),
                labelColor: Color(0xFF151C3C),
                unselectedLabelColor: Colors.grey,
                labelStyle:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                unselectedLabelStyle:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                tabs: [
                  Tab(text: 'All'),
                  Tab(text: 'Today'),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            TaskListView(
              tasks: _tasks,
              onToggle: _toggleTaskCompletion,
              onDelete: _deleteTask,
              username: widget.username,
            ),
            TaskListView(
              tasks: _tasks.where((task) {
                final today = DateTime.now();
                try {
                  final taskDate = DateTime.parse(task.dueDate);
                  return taskDate.year == today.year &&
                      taskDate.month == today.month &&
                      taskDate.day == today.day;
                } catch (_) {
                  return false;
                }
              }).toList(),
              onToggle: _toggleTaskCompletion,
              onDelete: _deleteTask,
              username: widget.username,
            ),
          ],
        ),
      ),
    );
  }
}

class TaskListView extends StatelessWidget {
  final List<Task> tasks;
  final Function(int) onToggle;
  final Function(int) onDelete;
  final String username;

  const TaskListView({
    super.key,
    required this.tasks,
    required this.onToggle,
    required this.onDelete,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return GestureDetector(
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddTaskScreen(
                  existingTask: task,
                  username: username, // ✅ Use the value passed into the widget
                ),
              ),
            );
            if (result == true && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Task updated')),
              );
            }
          },
          child: TaskTile(
            title: task.title,
            subject: task.description ?? '',
            dueDate: task.dueDate,
            isDone: task.isCompleted,
            onToggle: () => onToggle(index),
            onDelete: () => onDelete(task.id!),
          ),
        );
      },
    );
  }
}

class TaskTile extends StatelessWidget {
  final String title;
  final String subject;
  final String dueDate;
  final bool isDone;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.title,
    required this.subject,
    required this.dueDate,
    required this.isDone,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final parsedDate = DateTime.tryParse(dueDate);
    final isMissed = !isDone &&
        parsedDate != null &&
        parsedDate.isBefore(DateTime(now.year, now.month, now.day));

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: isMissed ? null : onToggle,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedCheckmark(isChecked: isDone),
                if (isMissed)
                  const Icon(Icons.lock, size: 18, color: Colors.grey),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  subject,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDate(dueDate),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (isDone)
                      const Text(
                        'Completed',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF6C63FF),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Task'),
                  content:
                      const Text('Are you sure you want to delete this task?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onDelete();
                      },
                      child: const Text('Delete',
                          style: TextStyle(color: Colors.redAccent)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _formatDate(String rawDate) {
    try {
      final date = DateTime.parse(rawDate);
      return DateFormat('MMM d, yyyy').format(date); // e.g. May 27, 2025
    } catch (_) {
      return rawDate;
    }
  }
}
