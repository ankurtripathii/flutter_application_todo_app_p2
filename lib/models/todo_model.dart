import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class TodoModel {
  final String id;
  String title;
  String description;
  bool isCompleted;
  String priority;
  DateTime createdAt;
  String userId;
  DateTime? reminderAt;
  bool hasReminder;
  int? notificationId;

  TodoModel({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.priority,
    required this.createdAt,
    required this.userId,
    this.reminderAt,
    this.hasReminder = false,
    this.notificationId,
  });

  factory TodoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TodoModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      isCompleted: data['isCompleted'] ?? false,
      priority: data['priority'] ?? 'medium',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      userId: data['userId'] ?? '',
      reminderAt: data['reminderAt'] != null
          ? (data['reminderAt'] as Timestamp).toDate()
          : null,
      hasReminder: data['hasReminder'] ?? false,
      notificationId: data['notificationId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'priority': priority,
      'createdAt': Timestamp.fromDate(createdAt),
      'userId': userId,
      'reminderAt':
          reminderAt != null ? Timestamp.fromDate(reminderAt!) : null,
      'hasReminder': hasReminder,
      'notificationId': notificationId,
    };
  }

  Color get priorityColor {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'low':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }
}
