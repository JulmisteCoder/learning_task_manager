import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../widgets/task_card.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../screens/categories_screen.dart';
import '../screens/focus_timer_screen.dart';
import '../screens/reminders_screen.dart';
import '../screens/add_task_screen.dart';
import '../services/quote_service.dart';
import '../theme.dart';

class HomeScreen extends StatefulWidget {
  final String username;
  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _quote = "";
  File? _profileImage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).loadTasks(widget.username);
    });
    _loadQuote();
    _loadProfileImage();
  }

  void _loadQuote() async {
    try {
      final quote = await QuoteService.getDailyQuote();
      setState(() => _quote = quote);
    } catch (e) {
      print("Error fetching quote: $e");
    }
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('profile_image_path');
    if (path != null && File(path).existsSync()) {
      setState(() => _profileImage = File(path));
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', pickedFile.path);
      setState(() => _profileImage = File(pickedFile.path));
    }
  }

  DateTime? getFullDueDateTime(Task task) {
    try {
      final date = DateFormat('yyyy-MM-dd').parse(task.dueDate);
      final time = (task.dueTime != null && task.dueTime!.isNotEmpty)
    ? DateFormat('HH:mm').parse(task.dueTime!)
    : DateTime(0);
      return DateTime(date.year, date.month, date.day, time.hour, time.minute);
    } catch (_) {
      return null;
    }
  }

  bool isTaskMissed(Task task) {
    final dueDate = getFullDueDateTime(task);
    if (dueDate == null) return false;
    return !task.isCompleted && dueDate.isBefore(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final themeProvider = Provider.of<ThemeProvider>(context);
    final today = DateTime.now();

    final todayTasks = taskProvider.tasks.where((task) {
      final dueDate = getFullDueDateTime(task);
      if (dueDate == null) return false;
      return DateTime(dueDate.year, dueDate.month, dueDate.day) ==
          DateTime(today.year, today.month, today.day);
    }).toList();

    final completedTasks = todayTasks.where((t) => t.isCompleted).length;
    final totalTasks = todayTasks.length;
    final progress = totalTasks == 0 ? 0.0 : completedTasks / totalTasks;

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.mainGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddTaskScreen(username: widget.username)),
            );
            taskProvider.loadTasks(widget.username);
          },
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.add),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting and Profile
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Hello, ${widget.username}",
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 28),
                          ),
                          const SizedBox(height: 4),
                          if (_quote.isNotEmpty)
                            Text(
                              _quote,
                              style: const TextStyle(
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                                color: Colors.black54,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    PopupMenuButton<String>(
                      iconSize: 48,
                      offset: const Offset(0, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      itemBuilder: (context) => [
                        const PopupMenuItem<String>(
                          value: 'change',
                          child: ListTile(
                            leading: Icon(Icons.image),
                            title: Text('Change profile picture'),
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'theme',
                          child: ListTile(
                            leading: Icon(themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
                            title: Text(themeProvider.isDarkMode ? 'Light mode' : 'Dark mode'),
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'signout',
                          child: ListTile(
                            leading: Icon(Icons.logout),
                            title: Text('Sign out'),
                          ),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'change') {
                          _pickImage();
                        } else if (value == 'theme') {
                          themeProvider.toggleTheme();
                        } else if (value == 'signout') {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Sign out tapped")),
                          );
                        }
                      },
                      child: CircleAvatar(
                        radius: 24,
                        backgroundImage: _profileImage != null
                            ? FileImage(_profileImage!)
                            : const AssetImage('profile.jpg') as ImageProvider,
                        backgroundColor: Colors.transparent,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(height: 4),
                Text(
                  "$completedTasks of $totalTasks tasks completed",
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    QuickActionBox(
                      icon: Icons.notifications,
                      label: "Reminders",
                      iconColor: AppColors.reminderOrange,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RemindersScreen()),
                        );
                      },
                    ),
                    QuickActionBox(
                      icon: Icons.timer,
                      label: "Focus timer",
                      iconColor: AppColors.focusBlue,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const FocusTimerScreen()),
                      ),
                    ),
                    QuickActionBox(
                      icon: Icons.folder,
                      label: "Categories",
                      iconColor: AppColors.secondary,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CategoriesScreen()),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Today's Tasks", style: Theme.of(context).textTheme.titleMedium),
                    IconButton(
                      icon: Icon(Icons.refresh, color: Theme.of(context).primaryColor),
                      onPressed: () => taskProvider.loadTasks(widget.username),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (todayTasks.isEmpty)
                  const Text("No tasks for today.",
                      style: TextStyle(fontSize: 16, color: Colors.grey))
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: todayTasks.length,
                    itemBuilder: (context, index) {
                      final task = todayTasks[index];
                      final isMissed = isTaskMissed(task);
                      return TaskCard(
                        task: task,
                        onToggle: isMissed
                            ? null
                            : () async {
                                await taskProvider.toggleTask(task);
                              },
                      );
                    },
                  ),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class QuickActionBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final VoidCallback onTap;

  const QuickActionBox({
    super.key,
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: 104,
          height: 120,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: iconColor),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
