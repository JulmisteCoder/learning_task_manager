import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';

Color getActivityColor(int completed, int total) {
  if (total == 0) return Colors.grey[300]!;

  double ratio = completed / total;
  if (ratio >= 0.9) return Colors.teal[900]!;
  if (ratio >= 0.7) return Colors.teal[700]!;
  if (ratio >= 0.5) return Colors.teal[500]!;
  if (ratio > 0.0) return Colors.teal[300]!;
  return Colors.red[300]!;
}

class ActivityCalendar extends StatefulWidget {
  final List<Task> tasks;

  const ActivityCalendar({super.key, required this.tasks});

  @override
  State<ActivityCalendar> createState() => _ActivityCalendarState();
}

class _ActivityCalendarState extends State<ActivityCalendar> {
  late Map<DateTime, List<Task>> tasksByDay;
  late DateTime selectedMonth;

  @override
  void initState() {
    super.initState();
    tasksByDay = _groupTasksByDate(widget.tasks);
    selectedMonth = DateTime.now();
  }

  Map<DateTime, List<Task>> _groupTasksByDate(List<Task> tasks) {
    final Map<DateTime, List<Task>> grouped = {};
    for (var task in tasks) {
      final date = DateTime.tryParse(task.dueDate);
      if (date != null) {
        final key = DateTime(date.year, date.month, date.day);
        grouped.putIfAbsent(key, () => []).add(task);
      }
    }
    return grouped;
  }

  void _changeMonth(int delta) {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final yearList = List.generate(15, (i) => DateTime.now().year - 5 + i);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with navigation and dropdown
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => _changeMonth(-1),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DropdownButton<int>(
                    value: selectedMonth.year,
                    underline: const SizedBox(),
                    items: yearList.map((year) {
                      return DropdownMenuItem(
                        value: year,
                        child: Text("$year", style: const TextStyle(fontWeight: FontWeight.w500)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedMonth = DateTime(value, selectedMonth.month);
                        });
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<int>(
                    value: selectedMonth.month,
                    underline: const SizedBox(),
                    items: List.generate(12, (i) {
                      final month = i + 1;
                      return DropdownMenuItem(
                        value: month,
                        child: Text(DateFormat.MMMM().format(DateTime(0, month))),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedMonth = DateTime(selectedMonth.year, value);
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => _changeMonth(1),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Weekday headers
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
              .map((d) => Expanded(
                  child: Center(
                      child: Text(d,
                          style: const TextStyle(fontWeight: FontWeight.bold)))))
              .toList(),
        ),
        const SizedBox(height: 4),
        _buildCalendarGrid(selectedMonth),
      ],
    );
  }

  Widget _buildCalendarGrid(DateTime month) {
    final year = month.year;
    final monthNum = month.month;
    final daysInMonth = DateUtils.getDaysInMonth(year, monthNum);
    final firstWeekday = DateTime(year, monthNum, 1).weekday % 7;

    final tiles = <Widget>[];

    // Empty boxes before the first weekday
    for (int i = 0; i < firstWeekday; i++) {
      tiles.add(const SizedBox(width: 30, height: 30));
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, monthNum, day);
      final tasks = tasksByDay[date] ?? [];
      final completed = tasks.where((t) => t.isCompleted).length;

      final color = getActivityColor(completed, tasks.length);
      final isLight = ThemeData.estimateBrightnessForColor(color) == Brightness.light;

      tiles.add(Container(
        margin: const EdgeInsets.all(2),
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '$day',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isLight ? Colors.black : Colors.white,
          ),
        ),
      ));
    }

    return Wrap(
      alignment: WrapAlignment.start,
      spacing: 4,
      runSpacing: 4,
      children: tiles,
    );
  }
}
