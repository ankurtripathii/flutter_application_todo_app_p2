import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/todo_model.dart';
import '../services/auth_service.dart';
import '../services/todo_service.dart';
import '../widgets/todo_card.dart';
import '../widgets/add_edit_todo_sheet.dart';
import 'reminders_screen.dart';

class HomeScreen extends StatefulWidget {
  final User user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _todoService = TodoService();
  final _authService = AuthService();
  String _filter = 'all';

  void _openAddSheet() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
        builder: (_) => AddEditTodoSheet(userId: widget.user.uid),
      );

  void _openEditSheet(TodoModel todo) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
        builder: (_) => AddEditTodoSheet(userId: widget.user.uid, todo: todo),
      );

  List<TodoModel> _applyFilter(List<TodoModel> todos) {
    switch (_filter) {
      case 'active':
        return todos.where((t) => !t.isCompleted).toList();
      case 'completed':
        return todos.where((t) => t.isCompleted).toList();
      default:
        return todos;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildFilterBar(),
            Expanded(
              child: StreamBuilder<List<TodoModel>>(
                stream: _todoService.getTodosStream(widget.user.uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final all = snapshot.data ?? [];
                  final filtered = _applyFilter(all);
                  final completed = all.where((t) => t.isCompleted).length;
                  final withReminders = all.where((t) => t.hasReminder).length;

                  if (all.isEmpty) return _buildEmpty();

                  return Column(
                    children: [
                      _buildStats(all.length, completed, withReminders, all),
                      Expanded(
                        child: filtered.isEmpty
                            ? _buildFilterEmpty()
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: filtered.length,
                                itemBuilder: (_, i) {
                                  final todo = filtered[i];
                                  return TodoCard(
                                    todo: todo,
                                    onToggle: () => _todoService.toggleTodo(
                                        widget.user.uid,
                                        todo.id,
                                        todo.isCompleted,
                                        todo.notificationId),
                                    onEdit: () => _openEditSheet(todo),
                                    onDelete: () => _todoService.deleteTodo(
                                        widget.user.uid,
                                        todo.id,
                                        todo.notificationId),
                                  );
                                },
                              ),
                      ),
                      if (completed > 0) _buildClearRow(all, completed),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
      ),
    );
  }

  Widget _buildHeader() {
    final name =
        widget.user.displayName ?? widget.user.email?.split('@')[0] ?? 'User';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hello, $name! 👋',
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87)),
                const Text("Here's your task list",
                    style: TextStyle(fontSize: 13, color: Colors.black45)),
              ],
            ),
          ),
          // Reminders bell icon
          StreamBuilder<List<TodoModel>>(
            stream: _todoService.getTodosStream(widget.user.uid),
            builder: (_, snapshot) {
              final todos = snapshot.data ?? [];
              final upcomingReminders = todos
                  .where((t) =>
                      t.hasReminder &&
                      t.reminderAt != null &&
                      t.reminderAt!.isAfter(DateTime.now()) &&
                      !t.isCompleted)
                  .length;
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined,
                        color: Colors.deepPurple),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => RemindersScreen(todos: todos)),
                    ),
                  ),
                  if (upcomingReminders > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$upcomingReminders',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          PopupMenuButton(
            icon: CircleAvatar(
              backgroundColor: Colors.deepPurple,
              radius: 18,
              child: Text(
                name[0].toUpperCase(),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            itemBuilder: (_) => <PopupMenuEntry>[
              PopupMenuItem(
                enabled: false,
                child: Text(widget.user.email ?? '',
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black45)),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(children: [
                  Icon(Icons.logout, size: 18, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Sign out', style: TextStyle(color: Colors.red)),
                ]),
              ),
            ],
            onSelected: (v) {
              if (v == 'logout') _authService.signOut();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStats(
      int total, int completed, int reminders, List<TodoModel> all) {
    final percent = total == 0 ? 0.0 : completed / total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.deepPurple,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$completed of $total tasks done',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13)),
                    Text('${(percent * 100).round()}%',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 6,
                  ),
                ),
                if (reminders > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.notifications_outlined,
                          color: Colors.white70, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '$reminders task${reminders > 1 ? 's' : ''} with reminders',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: ['all', 'active', 'completed'].map((f) {
          final isSelected = _filter == f;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _filter = f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: EdgeInsets.only(right: f != 'completed' ? 8 : 0),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.deepPurple : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected
                        ? Colors.deepPurple
                        : const Color(0xFFE0E0E0),
                  ),
                ),
                child: Text(
                  f[0].toUpperCase() + f.substring(1),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : Colors.black45),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildClearRow(List<TodoModel> todos, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: TextButton.icon(
        onPressed: () => _todoService.clearCompleted(widget.user.uid, todos),
        icon: const Icon(Icons.delete_sweep_outlined, color: Colors.red),
        label: Text('Clear $count completed task${count > 1 ? 's' : ''}',
            style: const TextStyle(color: Colors.red)),
      ),
    );
  }

  Widget _buildEmpty() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline,
                size: 72, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text('No tasks yet',
                style: TextStyle(fontSize: 18, color: Colors.black45)),
            const SizedBox(height: 8),
            const Text('Tap + to add your first task',
                style: TextStyle(fontSize: 14, color: Colors.black38)),
          ],
        ),
      );

  Widget _buildFilterEmpty() => Center(
        child: Text(
          _filter == 'active' ? 'No active tasks!' : 'No completed tasks yet.',
          style: const TextStyle(fontSize: 15, color: Colors.black38),
        ),
      );
}
