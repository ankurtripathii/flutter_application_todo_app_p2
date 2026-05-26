import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/todo_model.dart';
import 'notification_service.dart';

class TodoService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  CollectionReference _userTodos(String userId) =>
      _firestore.collection('users').doc(userId).collection('todos');

  Stream<List<TodoModel>> getTodosStream(String userId) {
    return _userTodos(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => TodoModel.fromFirestore(doc)).toList());
  }

  Future<void> addTodo({
    required String userId,
    required String title,
    required String description,
    required String priority,
    DateTime? reminderAt,
  }) async {
    final notificationId = reminderAt != null
        ? _notificationService.generateNotificationId(
            DateTime.now().millisecondsSinceEpoch.toString())
        : null;

    final data = {
      'title': title,
      'description': description,
      'isCompleted': false,
      'priority': priority,
      'createdAt': Timestamp.fromDate(DateTime.now()),
      'userId': userId,
      'reminderAt': reminderAt != null ? Timestamp.fromDate(reminderAt) : null,
      'hasReminder': reminderAt != null,
      'notificationId': notificationId,
    };

    final docRef = await _userTodos(userId).add(data);

    // Schedule notification if reminder set
    if (reminderAt != null && notificationId != null) {
      await _notificationService.scheduleNotification(
        id: notificationId,
        title: '⏰ Task Reminder',
        body: title,
        scheduledAt: reminderAt,
      );
    }
  }

  Future<void> updateTodo({
    required String userId,
    required String todoId,
    required String title,
    required String description,
    required String priority,
    DateTime? reminderAt,
    int? oldNotificationId,
  }) async {
    // Cancel old notification
    if (oldNotificationId != null) {
      await _notificationService.cancelNotification(oldNotificationId);
    }

    int? newNotificationId;
    if (reminderAt != null) {
      newNotificationId =
          _notificationService.generateNotificationId(todoId);
      await _notificationService.scheduleNotification(
        id: newNotificationId,
        title: '⏰ Task Reminder',
        body: title,
        scheduledAt: reminderAt,
      );
    }

    await _userTodos(userId).doc(todoId).update({
      'title': title,
      'description': description,
      'priority': priority,
      'reminderAt': reminderAt != null ? Timestamp.fromDate(reminderAt) : null,
      'hasReminder': reminderAt != null,
      'notificationId': newNotificationId,
    });
  }

  Future<void> toggleTodo(
      String userId, String todoId, bool current, int? notificationId) async {
    await _userTodos(userId).doc(todoId).update({'isCompleted': !current});

    // Cancel notification when task is marked done
    if (!current && notificationId != null) {
      await _notificationService.cancelNotification(notificationId);
    }
  }

  Future<void> deleteTodo(
      String userId, String todoId, int? notificationId) async {
    if (notificationId != null) {
      await _notificationService.cancelNotification(notificationId);
    }
    await _userTodos(userId).doc(todoId).delete();
  }

  Future<void> clearCompleted(String userId, List<TodoModel> todos) async {
    final completed = todos.where((t) => t.isCompleted).toList();
    final batch = _firestore.batch();

    for (final todo in completed) {
      if (todo.notificationId != null) {
        await _notificationService.cancelNotification(todo.notificationId!);
      }
      batch.delete(_userTodos(userId).doc(todo.id));
    }
    await batch.commit();
  }
}
