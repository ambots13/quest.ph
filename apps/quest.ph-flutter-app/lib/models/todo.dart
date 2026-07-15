import 'package:flutter/foundation.dart';

class Todo {
  final String id;
  final String title;
  bool completed;
  final DateTime createdAt;

  Todo({
    required this.id,
    required this.title,
    this.completed = false,
    required this.createdAt,
  });

  factory Todo.fromJson(Map<String, dynamic> json) {
    print('Parsing Todo from JSON: $json'); // Debug print

    if (json['id'] == null) {
      throw const FormatException('Missing required field: id');
    }

    DateTime parsedCreatedAt;
    if (json['createdAt'] is Map) {
      // Handle Firestore Timestamp format
      final Map<String, dynamic> createdAtMap = json['createdAt'];
      final int seconds = createdAtMap['_seconds'];
      final int nanoseconds = createdAtMap['_nanoseconds'];
      parsedCreatedAt = DateTime.fromMicrosecondsSinceEpoch(
          seconds * 1000000 + nanoseconds ~/ 1000);
    } else if (json['createdAt'] is String) {
      // Handle ISO 8601 string format
      parsedCreatedAt = DateTime.parse(json['createdAt'] as String);
    } else {
      // Fallback or throw error if format is unexpected
      parsedCreatedAt = DateTime.now(); // Or handle as an error
    }

    return Todo(
      id: json['id'] as String,
      title: json['title'] as String,
      completed: json['completed'] as bool? ?? false,
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'completed': completed,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Todo(id: $id, title: $title, completed: $completed, createdAt: $createdAt)';
  }
}
