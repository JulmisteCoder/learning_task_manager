import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import 'animations.dart';

class TaskCard extends StatefulWidget {
  final Task task;
  final VoidCallback? onToggle; // ✅ made nullable

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 450),
      vsync: this,
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String getFormattedDate() {
    final today = DateTime.now();
    final due = DateTime.tryParse(widget.task.dueDate);
    if (due == null) return '';
    if (due.year == today.year && due.month == today.month && due.day == today.day) {
      return 'Today';
    }
    return DateFormat('MMM d, yyyy').format(due);
  }

  bool isTaskMissed() {
  try {
    final date = DateFormat('yyyy-MM-dd').parse(widget.task.dueDate);
    final time = widget.task.dueTime != null
        ? DateFormat('HH:mm').parse(widget.task.dueTime!)
        : DateTime(0); // fallback to midnight

    final fullDue = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    return !widget.task.isCompleted && fullDue.isBefore(DateTime.now());
  } catch (e) {
    return false;
  }
}

  Map<String, dynamic> getCategoryStyle(String category) {
    switch (category.toLowerCase()) {
      case 'reading':
        return {
          'icon': Icons.menu_book,
          'color': Colors.blue.shade50,
          'border': Colors.blue,
        };
      case 'studying':
        return {
          'icon': Icons.school,
          'color': Colors.green.shade50,
          'border': Colors.green,
        };
      case 'work':
        return {
          'icon': Icons.work,
          'color': Colors.purple.shade50,
          'border': Colors.purple,
        };
      default:
        return {
          'icon': Icons.task_alt,
          'color': Colors.grey.shade100,
          'border': Colors.grey,
        };
    }
  }

  Widget _buildCategoryBadge(String category, Color borderColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: borderColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        category,
        style: const TextStyle(
          fontSize: 11,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    print("🧾 ${task.title} - isCompleted = ${task.isCompleted}");
    final style = getCategoryStyle(task.category ?? 'other');
    final icon = style['icon'] as IconData;
    final bgColor = style['color'] as Color;
    final borderColor = style['border'] as Color;
    final missed = isTaskMissed();

    return SlideTransition(
      position: _offsetAnimation,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border(left: BorderSide(color: borderColor, width: 5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            missed
                ? const Icon(Icons.lock, color: Colors.grey, size: 26)
                : GestureDetector(
                    onTap: widget.onToggle != null ? () => widget.onToggle!() : null,
                    child: AnimatedCheckmark(isChecked: task.isCompleted),
                  ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(icon, size: 18, color: borderColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          task.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (task.category != null && task.category!.isNotEmpty)
                    _buildCategoryBadge(task.category!, borderColor),
                  const SizedBox(height: 4),
                  if (task.description != null && task.description!.isNotEmpty)
                    Text(
                      task.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        getFormattedDate(),
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      if (task.isCompleted)
                        const Text(
                          'Completed',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF6C63FF),
                          ),
                        )
                      else if (missed)
                        const Text(
                          'Missed',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.redAccent,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
