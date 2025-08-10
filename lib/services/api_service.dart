import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class ApiService {
  static const String baseUrl = 'https://flask-api-sk01.onrender.com';

  /// Fetch tasks from the backend for the given username
  static Future<List<Task>> fetchTasks(String username) async {
    final url = Uri.parse('$baseUrl/api/tasks?username=$username');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Task.fromJson(json)).toList();
      } else {
        print('❌ Failed to load tasks. Status code: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Error fetching tasks: $e');
      return [];
    }
  }

  /// Save a new task to the backend
  static Future<bool> addTask(Map<String, dynamic> taskData) async {
    final url = Uri.parse('$baseUrl/api/tasks');

    try {
      print('📤 Sending task: $taskData');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(taskData),
      );

      print('🔁 Response status: ${response.statusCode}');
      print('🔁 Response body: ${response.body}');

      return response.statusCode == 201;
    } catch (e) {
      print('❌ Error adding task: $e');
      return false;
    }
  }

  /// Delete task from the database
  static Future<bool> deleteTask(int id) async {
    final url = Uri.parse('$baseUrl/api/tasks/$id');

    try {
      final response = await http.delete(url);
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error deleting task: $e');
      return false;
    }
  }

  /// Update task
  static Future<bool> updateTask(int id, Map<String, dynamic> taskData) async {
    final url = Uri.parse('$baseUrl/api/tasks/$id');

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(taskData),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating task: $e');
      return false;
    }
  }

  /// Mark task completed
  static Future<bool> markTaskCompleted(int id, bool isCompleted) async {
    final url = Uri.parse('$baseUrl/api/tasks/$id/complete');

    try {
      final response = await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'is_completed': isCompleted}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating task completion: $e');
      return false;
    }
  }

  /// Login user
  static Future<Map<String, dynamic>?> loginUser(String username, String password) async {
    final url = Uri.parse('$baseUrl/api/login');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  /// Register user
  static Future<bool> registerUser(String username, String password) async {
    final url = Uri.parse('$baseUrl/api/register');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Registration error: $e');
      return false;
    }
  }

  static Future<List<Task>> fetchReminderTasks() async {
  final response = await http.get(Uri.parse('$baseUrl/api/reminder_tasks'));
  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    return data.map((json) => Task.fromMap(json)).toList();
  } else {
    throw Exception('Failed to load reminder tasks');
  }
}

static Future<List<String>> fetchCategories() async {
  final response = await http.get(Uri.parse('$baseUrl/api/categories'));
  print('GET /api/categories => ${response.statusCode}: ${response.body}');
  if (response.statusCode == 200) {
    return List<String>.from(jsonDecode(response.body));
  } else {
    throw Exception('Failed to fetch categories');
  }
}

static Future<void> addCategory(String name) async {
  final response = await http.post(
    Uri.parse('$baseUrl/api/categories'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'name': name}),
  );
  print('POST /api/categories => ${response.statusCode}: ${response.body}');
  if (response.statusCode != 201) {
    throw Exception('Failed to add category');
  }
}

static Future<void> updateCategory(String oldName, String newName) async {
  final response = await http.put(
    Uri.parse('$baseUrl/api/categories/$oldName'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'new_name': newName}),
  );
  if (response.statusCode != 200) {
    throw Exception('Failed to update category');
  }
}

static Future<void> deleteCategory(String name) async {
  final response = await http.delete(Uri.parse('$baseUrl/api/categories/$name'));
  if (response.statusCode != 200) {
    throw Exception('Failed to delete category');
  }
}
}
