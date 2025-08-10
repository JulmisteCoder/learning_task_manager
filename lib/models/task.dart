class Task {
  final int? id; // Changed from String? to int? for consistency with PostgreSQL
  final String title;
  final String? description;
  final String dueDate;
  final String? dueTime;
  final bool isCompleted;
  final bool reminder;
  final bool priority;
  final String category;
  final String? createdBy;

  Task({
    this.id,
    required this.title,
    this.description,
    required this.dueDate,
    this.dueTime,
    this.isCompleted = false,
    this.reminder = false,
    this.priority = false,
    required this.category,
    this.createdBy,
  });

  /// Converts to map for local SQLite storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'due_date': dueDate,
      'due_time': dueTime,
      'is_completed': isCompleted,
      'reminder': reminder,
      'priority': priority,
      'category': category,
    };
  }

  /// Converts from local SQLite-style map
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      dueDate: map['due_date'],
      dueTime: map['due_time'],
      isCompleted: map['is_completed'] == 1,
      reminder: map['reminder'] == 1,
      priority: map['priority'] == 1,
      category: map['category'] ?? 'Uncategorized',
    );
  }

  /// Converts from backend JSON
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      dueDate: json['due_date'],
      dueTime: json['due_time'] is String ? json['due_time'] : null,
      isCompleted: json['is_completed'] == true,
      reminder: json['reminder'] is bool
          ? json['reminder']
          : json['reminder'].toString().toLowerCase() == 'true',
      priority: json['priority'] is bool
          ? json['priority']
          : json['priority'].toString().toLowerCase() == 'true',
      category: json['category'] ?? 'Uncategorized',
      createdBy: json['created_by'],
    );
  }

  /// Converts to backend JSON
  Map<String, dynamic> toJson({bool includeCompleted = true}) {
    final map = {
      'title': title,
      'description': description,
      'due_date': dueDate,
      'due_time': dueTime,
      'reminder': reminder,
      'priority': priority,
      'category': category,
      'created_by': createdBy,
    };

    if (includeCompleted) {
      map['is_completed'] = isCompleted;
    }

    return map;
  }
}
