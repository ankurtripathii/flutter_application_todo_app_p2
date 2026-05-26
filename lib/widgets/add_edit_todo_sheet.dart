import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/todo_model.dart';
import '../services/todo_service.dart';

class AddEditTodoSheet extends StatefulWidget {
  final String userId;
  final TodoModel? todo;

  const AddEditTodoSheet({super.key, required this.userId, this.todo});

  @override
  State<AddEditTodoSheet> createState() => _AddEditTodoSheetState();
}

class _AddEditTodoSheetState extends State<AddEditTodoSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _todoService = TodoService();

  String _priority = 'medium';
  bool _hasReminder = false;
  DateTime? _reminderDate;
  TimeOfDay? _reminderTime;
  bool _isLoading = false;

  bool get _isEditing => widget.todo != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleController.text = widget.todo!.title;
      _descController.text = widget.todo!.description;
      _priority = widget.todo!.priority;
      _hasReminder = widget.todo!.hasReminder;
      if (widget.todo!.reminderAt != null) {
        _reminderDate = widget.todo!.reminderAt;
        _reminderTime = TimeOfDay.fromDateTime(widget.todo!.reminderAt!);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  DateTime? get _combinedReminderDateTime {
    if (!_hasReminder || _reminderDate == null || _reminderTime == null) {
      return null;
    }
    return DateTime(
      _reminderDate!.year,
      _reminderDate!.month,
      _reminderDate!.day,
      _reminderTime!.hour,
      _reminderTime!.minute,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _reminderDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Colors.deepPurple),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _reminderDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Colors.deepPurple),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate reminder time is in future
    final reminderDt = _combinedReminderDateTime;
    if (_hasReminder && reminderDt != null &&
        reminderDt.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Reminder time must be in the future'),
            backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (_isEditing) {
        await _todoService.updateTodo(
          userId: widget.userId,
          todoId: widget.todo!.id,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          priority: _priority,
          reminderAt: _hasReminder ? reminderDt : null,
          oldNotificationId: widget.todo!.notificationId,
        );
      } else {
        await _todoService.addTodo(
          userId: widget.userId,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          priority: _priority,
          reminderAt: _hasReminder ? reminderDt : null,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  _isEditing ? 'Edit task' : 'New task',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 12),

            // Title
            TextFormField(
              controller: _titleController,
              autofocus: true,
              decoration: _inputDeco('Task title', Icons.task_alt),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Enter a title' : null,
            ),
            const SizedBox(height: 10),

            // Description
            TextFormField(
              controller: _descController,
              maxLines: 2,
              decoration: _inputDeco('Description (optional)', Icons.notes),
            ),
            const SizedBox(height: 14),

            // Priority
            const Text('Priority',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54)),
            const SizedBox(height: 6),
            Row(
              children: ['low', 'medium', 'high'].map((p) {
                final colors = {
                  'low': Colors.green,
                  'medium': Colors.orange,
                  'high': Colors.red
                };
                final isSelected = _priority == p;
                final color = colors[p]!;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _priority = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin:
                          EdgeInsets.only(right: p != 'high' ? 8 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withOpacity(0.12)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? color
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        p[0].toUpperCase() + p.substring(1),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? color : Colors.black45,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Reminder toggle
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _hasReminder
                    ? Colors.deepPurple.withOpacity(0.05)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _hasReminder
                      ? Colors.deepPurple.withOpacity(0.3)
                      : Colors.grey.shade200,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.notifications_outlined,
                          color: _hasReminder
                              ? Colors.deepPurple
                              : Colors.black38,
                          size: 22),
                      const SizedBox(width: 10),
                      const Text('Set reminder',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w500)),
                      const Spacer(),
                      Switch.adaptive(
                        value: _hasReminder,
                        onChanged: (val) {
                          setState(() {
                            _hasReminder = val;
                            if (val && _reminderDate == null) {
                              _reminderDate = DateTime.now()
                                  .add(const Duration(hours: 1));
                              _reminderTime = TimeOfDay.fromDateTime(
                                  DateTime.now()
                                      .add(const Duration(hours: 1)));
                            }
                          });
                        },
                        activeColor: Colors.deepPurple,
                      ),
                    ],
                  ),
                  if (_hasReminder) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: _pickDate,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: Colors.deepPurple.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today_outlined,
                                      size: 16, color: Colors.deepPurple),
                                  const SizedBox(width: 6),
                                  Text(
                                    _reminderDate != null
                                        ? DateFormat('MMM d, yyyy')
                                            .format(_reminderDate!)
                                        : 'Pick date',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: _reminderDate != null
                                            ? Colors.black87
                                            : Colors.black38),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: _pickTime,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: Colors.deepPurple.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.access_time,
                                      size: 16, color: Colors.deepPurple),
                                  const SizedBox(width: 6),
                                  Text(
                                    _reminderTime != null
                                        ? _reminderTime!.format(context)
                                        : 'Pick time',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: _reminderTime != null
                                            ? Colors.black87
                                            : Colors.black38),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_combinedReminderDateTime != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.info_outline,
                              size: 14, color: Colors.deepPurple),
                          const SizedBox(width: 4),
                          Text(
                            'Reminder: ${DateFormat('MMM d, h:mm a').format(_combinedReminderDateTime!)}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.deepPurple),
                          ),
                        ],
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text(
                        _isEditing ? 'Update task' : 'Add task',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.black38),
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Colors.deepPurple, width: 1.5)),
    );
  }
}
