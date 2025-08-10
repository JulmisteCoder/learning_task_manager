import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../services/api_service.dart';
import '../theme.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../main.dart'; // for flutterLocalNotificationsPlugin instance
import 'dart:convert';
import 'package:http/http.dart' as http;

class AddTaskScreen extends StatefulWidget {
  final Task? existingTask;
  final String username;

  const AddTaskScreen({super.key, this.existingTask, required this.username});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _selectedCategory = 'Choose category';
  DateTime? _dueDate;
  bool _reminder = false;
  bool _priority = false;
  List<String> _categories = ['Choose category'];

  List<String> _users = [];
  String? _selectedUser;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _fetchUsers();

    if (widget.existingTask != null) {
      _titleController.text = widget.existingTask!.title;
      _descriptionController.text = widget.existingTask!.description ?? '';
      _selectedCategory = widget.existingTask!.category;
      _dueDate = DateTime.tryParse(widget.existingTask!.dueDate);
      _reminder = widget.existingTask!.reminder;
      _priority = widget.existingTask!.priority;
    }
  }

  Future<void> _fetchCategories() async {
    try {
      final cats = await ApiService.fetchCategories();
      setState(() {
        _categories = ['Choose category', ...cats];
      });
    } catch (e) {
      print("Failed to load categories: $e");
    }
  }

  Future<void> _fetchUsers() async {
  final response = await http.get(Uri.parse('${ApiService.baseUrl}/api/users'));
  if (response.statusCode == 200) {
    setState(() {
      _users = List<String>.from(jsonDecode(response.body));
    });
  } else {
    print('Failed to load users');
  }
}

  Future<void> scheduleNotification(String title, DateTime scheduledTime) async {
    final tz.TZDateTime tzTime = tz.TZDateTime.from(scheduledTime, tz.local);
    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      '⏰ Reminder',
      'Task "$title" is due soon!',
      tzTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_channel',
          'Task Reminders',
          channelDescription: 'Reminders for due tasks',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  String formatRelativeDate(DateTime dueDate) {
    final now = DateTime.now();
    final difference = dueDate.difference(now).inDays;
    if (difference == 0) return "Today";
    if (difference == 1) return "Tomorrow";
    if (difference > 1) return "In $difference days";
    if (difference == -1) return "Yesterday";
    return "${-difference} days ago";
  }

  Future<void> _saveTask() async {
  if (_titleController.text.isEmpty || _dueDate == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please fill in Task Title and Due Date')),
    );
    return;
  }

  final taskData = {
    'title': _titleController.text,
    'description': _descriptionController.text,
    'category': _selectedCategory,
    'due_date': DateFormat('yyyy-MM-dd').format(_dueDate!),
    'due_time': DateFormat('HH:mm').format(_dueDate!),
    'priority': _priority,
    'reminder': _reminder,
    'created_by': widget.username,
    'created_for': _selectedUser ?? widget.username, // ✅ fallback to self
  };

  bool success = false;

  if (widget.existingTask != null && widget.existingTask!.id != null) {
    success = await ApiService.updateTask(widget.existingTask!.id!, taskData);
  } else {
    final response = await http.post(
      Uri.parse('${ApiService.baseUrl}/api/tasks'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(taskData),
    );
    success = response.statusCode == 201;
  }

  if (success) {
    if (_reminder) {
      final reminderTime = _dueDate!.subtract(const Duration(hours: 1));
      if (reminderTime.isAfter(DateTime.now())) {
        await scheduleNotification(_titleController.text, reminderTime);
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.existingTask != null ? 'Task updated!' : 'Task saved!')),
    );
    Navigator.pop(context, true);
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Failed to save task')),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    if (_selectedCategory != 'Choose category' && !_categories.contains(_selectedCategory)) {
      _categories.insert(0, _selectedCategory);
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.existingTask != null ? 'Edit Task' : 'New Task',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24),
        ),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Task Title'),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedCategory == 'Choose category' ? null : _selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _categories.map((category) => DropdownMenuItem(
                  value: category,
                  child: Text(category),
                )).toList(),
                onChanged: (value) => setState(() => _selectedCategory = value!),
              ),
              const SizedBox(height: 20),
              if (_users.isNotEmpty && widget.username == 'admin') ...[
                DropdownButtonFormField<String>(
                  value: _selectedUser,
                  decoration: const InputDecoration(labelText: 'Assign to User'),
                  items: _users.map((user) => DropdownMenuItem(
                    value: user,
                    child: Text(user),
                  )).toList(),
                  onChanged: (value) => setState(() => _selectedUser = value),
                ),
                const SizedBox(height: 20),
              ],
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 20, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Text(
                    _dueDate != null ? formatRelativeDate(_dueDate!) : 'Select date',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.edit_calendar, color: AppColors.primary),
                    onPressed: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (pickedDate != null) {
                        final pickedTime = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        final time = pickedTime ?? const TimeOfDay(hour: 0, minute: 0);
                        setState(() {
                          _dueDate = DateTime(
                            pickedDate.year,
                            pickedDate.month,
                            pickedDate.day,
                            time.hour,
                            time.minute,
                          );
                        });
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Reminder'),
                value: _reminder,
                onChanged: (value) => setState(() => _reminder = value),
              ),
              SwitchListTile(
                title: const Text('Priority'),
                value: _priority,
                onChanged: (value) => setState(() => _priority = value),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _saveTask,
                  child: Text(widget.existingTask != null ? 'Update Task' : 'Save Task'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
