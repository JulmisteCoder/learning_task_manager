import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../widgets/activity_calendar.dart';

const Color lightPurple = Color(0xFFE6E0F8);
const Color softLavender = Color(0xFFF2EDFF);
const Color purpleText = Color(0xFF4A3780);

class ChartsScreen extends StatelessWidget {
  const ChartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = Provider.of<TaskProvider>(context).tasks;

    final totalTasks = tasks.length;
    final completedTasks = tasks.where((t) => t.isCompleted).length;
    final missedTasks = tasks.where((t) => !t.isCompleted).length;
    double completionRatio = totalTasks == 0 ? 0.0 : completedTasks / totalTasks;

    final Map<int, int> tasksPerDay = {0: 0, 1: 0, 2: 0, 3: 0, 4: 0};

    for (var task in tasks) {
      final dueDate = DateTime.tryParse(task.dueDate);
      if (dueDate != null && task.isCompleted) {
        if (dueDate.weekday >= 1 && dueDate.weekday <= 5) {
          tasksPerDay[dueDate.weekday - 1] = (tasksPerDay[dueDate.weekday - 1] ?? 0) + 1;
        }
      }
    }

    return Scaffold(
      backgroundColor: softLavender,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: softLavender,
        centerTitle: true,
        title: const Text(
          "Charts Dashboard",
          style: TextStyle(
            color: purpleText,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProgressCircle("${((1 - completionRatio) * 100).round()}%", "Tasks Missed", 1 - completionRatio),
            _buildCard(
              "Tasks Completed Per Day",
              Icons.bar_chart,
              SizedBox(height: 100, child: BarChartSection(tasksPerDay: tasksPerDay)),
            ),
            _buildCard(
              "Tasks Missed",
              Icons.cancel,
              Text(
                "$missedTasks",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: purpleText),
              ),
            ),
            _buildProgressCircle("${(completionRatio * 100).round()}%", "Focus Completion", completionRatio),
            _buildCard(
              "Productivity Rating",
              Icons.track_changes, // Changed to represent target/success
              buildProductivityRating(completionRatio),
            ),
            _buildCard(
              "Activity Calendar",
              Icons.calendar_today,
              ActivityCalendar(tasks: tasks),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCircle(String label, String? subtext, double value) {
    return _buildCard(
      subtext ?? label,
      Icons.circle,
      SizedBox(
        height: 120,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: CircularProgressIndicator(
                value: value,
                strokeWidth: 10,
                valueColor: const AlwaysStoppedAnimation<Color>(purpleText),
                backgroundColor: Colors.grey[300],
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: purpleText, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, IconData icon, Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lightPurple,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: purpleText),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(color: purpleText, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget buildProductivityRating(double ratio) {
    int rating = (ratio * 5).round();

    Color getColor(int index) {
      if (index < rating) {
        if (rating <= 2) return Colors.redAccent;
        if (rating == 3) return Colors.amber;
        return const Color(0xFF4CAF50); // Deep green
      } else {
        return Colors.grey[300]!;
      }
    }

    String getLabel(int rating) {
      switch (rating) {
        case 0:
        case 1:
          return "Needs Improvement";
        case 2:
          return "Getting There";
        case 3:
          return "Good Job";
        case 4:
          return "Great!";
        case 5:
          return "Excellent!";
        default:
          return "";
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(5, (index) {
            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(
                Icons.circle,
                size: 14,
                color: getColor(index),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          getLabel(rating),
          style: TextStyle(
            fontSize: 14,
            color: rating >= 4
                ? const Color(0xFF388E3C)
                : (rating == 3 ? Colors.amber[800] : Colors.redAccent),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class BarChartSection extends StatelessWidget {
  final Map<int, int> tasksPerDay;
  const BarChartSection({super.key, required this.tasksPerDay});

  static BarChartGroupData _buildGroup(int x, int y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y.toDouble(),
          color: purpleText,
          width: 14,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final barGroups = List.generate(5, (index) {
      final count = tasksPerDay[index] ?? 0;
      return _buildGroup(index, count);
    });

    return BarChart(
      BarChartData(
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 28),
          ),
          rightTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                const days = ['M', 'T', 'W', 'T', 'F'];
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    days[value.toInt()],
                    style: const TextStyle(color: purpleText, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: barGroups,
      ),
    );
  }
}
