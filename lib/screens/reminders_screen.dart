import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/todo_model.dart';

class RemindersScreen extends StatelessWidget {
  final List<TodoModel> todos;
  const RemindersScreen({super.key, required this.todos});

  @override
  Widget build(BuildContext context) {
    final withReminders = todos.where((t) => t.hasReminder && t.reminderAt != null).toList()
      ..sort((a, b) => a.reminderAt!.compareTo(b.reminderAt!));

    final upcoming = withReminders
        .where((t) => t.reminderAt!.isAfter(DateTime.now()) && !t.isCompleted)
        .toList();
    final past = withReminders
        .where((t) =>
            t.reminderAt!.isBefore(DateTime.now()) || t.isCompleted)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text('Reminders',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: withReminders.isEmpty
          ? _buildEmpty()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildStatRow(upcoming.length, past.length),
                const SizedBox(height: 16),
                if (upcoming.isNotEmpty) ...[
                  _buildSectionHeader('Upcoming', Icons.schedule_outlined,
                      Colors.deepPurple),
                  const SizedBox(height: 8),
                  ...upcoming.map((t) => _buildReminderCard(t, true)),
                ],
                if (past.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildSectionHeader(
                      'Sent / Completed', Icons.check_circle_outline, Colors.green),
                  const SizedBox(height: 8),
                  ...past.map((t) => _buildReminderCard(t, false)),
                ],
              ],
            ),
    );
  }

  Widget _buildStatRow(int upcoming, int sent) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text('$upcoming',
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple)),
                const Text('Upcoming',
                    style: TextStyle(fontSize: 12, color: Colors.deepPurple)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text('$sent',
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.green)),
                const Text('Sent',
                    style: TextStyle(fontSize: 12, color: Colors.green)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(title,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color)),
      ],
    );
  }

  Widget _buildReminderCard(TodoModel todo, bool isUpcoming) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isUpcoming
              ? Colors.deepPurple.withOpacity(0.2)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isUpcoming
                  ? Colors.deepPurple.withOpacity(0.1)
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isUpcoming ? Icons.notifications_outlined : Icons.check_circle_outline,
              color: isUpcoming ? Colors.deepPurple : Colors.green,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todo.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: todo.isCompleted
                        ? Colors.grey.shade400
                        : Colors.black87,
                    decoration: todo.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 12, color: Colors.black38),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('MMM d, yyyy – h:mm a')
                          .format(todo.reminderAt!),
                      style: const TextStyle(
                          fontSize: 12, color: Colors.black45),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isUpcoming
                  ? Colors.deepPurple.withOpacity(0.1)
                  : Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isUpcoming ? 'Upcoming' : 'Sent',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isUpcoming ? Colors.deepPurple : Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined,
              size: 72, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('No reminders set',
              style: TextStyle(fontSize: 16, color: Colors.black45)),
          const SizedBox(height: 8),
          const Text('Add a reminder when creating a task',
              style: TextStyle(fontSize: 13, color: Colors.black38)),
        ],
      ),
    );
  }
}
