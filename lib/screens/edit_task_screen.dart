import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class EditTaskScreen extends StatefulWidget {
  final String taskId;
  final Map<String, dynamic> task;

  const EditTaskScreen({
    super.key,
    required this.taskId,
    required this.task,
  });

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  late TextEditingController titleController;
  late TextEditingController subjectController;
  late TextEditingController notesController;

  late String selectedType;
  late DateTime selectedDate;
  late TimeOfDay selectedTime;

  bool isSaving = false;

  final Color navy = const Color(0xFF172A46);
  final Color blue = const Color(0xFF2563EB);
  final Color textGrey = const Color(0xFF6B7A90);

  final List<String> types = [
    'To Do',
    'Assignment',
    'Quiz',
    'Project',
    'Lab',
  ];

  @override
  void initState() {
    super.initState();

    final dueDate = (widget.task['dueDate'] as Timestamp).toDate();

    titleController = TextEditingController(text: widget.task['title']);
    subjectController = TextEditingController(text: widget.task['subject']);
    notesController = TextEditingController(text: widget.task['notes']);

    selectedType = widget.task['type'] ?? 'Assignment';
    selectedDate = dueDate;
    selectedTime = TimeOfDay(hour: dueDate.hour, minute: dueDate.minute);
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  Future<void> _updateTask() async {
  if (titleController.text.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please enter task title'),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  setState(() => isSaving = true);

  final updatedDueDate = DateTime(
    selectedDate.year,
    selectedDate.month,
    selectedDate.day,
    selectedTime.hour,
    selectedTime.minute,
  );

  try {
    await widget.task['ref'].update({
      'title': titleController.text.trim(),
      'subject': subjectController.text.trim().isEmpty
          ? 'No subject'
          : subjectController.text.trim(),
      'type': selectedType,
      'dueDate': Timestamp.fromDate(updatedDueDate),
      'notes': notesController.text.trim(),
    });

    await NotificationService.cancelTaskNotifications(widget.taskId);

    final prefs = await SharedPreferences.getInstance();

    final notificationsOn = prefs.getBool('notificationsOn') ?? true;
    final reminderTime = prefs.getString('reminderTime') ?? 'Due day';
    final overdueAlert = prefs.getBool('overdueAlert') ?? true;

    if (notificationsOn) {
      DateTime reminderDate = updatedDueDate;

      if (reminderTime == '3 days before') {
        reminderDate = updatedDueDate.subtract(const Duration(days: 3));
      } else if (reminderTime == '1 day before') {
        reminderDate = updatedDueDate.subtract(const Duration(days: 1));
      } else {
        reminderDate = updatedDueDate;
      }

      await NotificationService.scheduleTaskReminder(
        id: widget.taskId.hashCode,
        title: 'EduTracker Reminder',
        body: '${titleController.text.trim()} is due soon',
        scheduledTime: reminderDate,
      );

      if (overdueAlert) {
        await NotificationService.scheduleOverdueAlert(
          id: widget.taskId.hashCode + 100000,
          title: 'Task Overdue',
          body:
              '${titleController.text.trim()} is overdue. Mark as done if completed.',
          scheduledTime: updatedDueDate.add(const Duration(minutes: 1)),
        );
      }
    }

    if (!mounted) return;
    Navigator.pop(context);
  } catch (e) {
    debugPrint('UPDATE TASK ERROR: $e');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to update task: $e'),
        backgroundColor: Colors.red,
      ),
    );
  } finally {
    if (mounted) setState(() => isSaving = false);
  }
}

  String _dateText() {
    return '${selectedDate.day.toString().padLeft(2, '0')}-'
        '${selectedDate.month.toString().padLeft(2, '0')}-'
        '${selectedDate.year}';
  }

  String _timeText() {
    return '${selectedTime.hour.toString().padLeft(2, '0')}:'
        '${selectedTime.minute.toString().padLeft(2, '0')}';
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 24),
      child: Text(
        text,
        style: TextStyle(
          color: textGrey,
          fontSize: 14,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Color(0xFFE5EAF1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: Color(0xFFE5EAF1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: blue, width: 1.5),
        ),
      ),
    );
  }

  Widget _dateTimeRow({
    required String title,
    required String value,
    required VoidCallback onTap,
    bool showDivider = false,
  }) {
    return Column(
      children: [
        if (showDivider)
          const Divider(height: 1, color: Color(0xFFE8EDF3)),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            color: Colors.transparent,
            child: Row(
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  value,
                  style: TextStyle(
                    color: blue,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, color: textGrey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
          children: [
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back_ios_new_rounded, color: blue),
                  onPressed: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Text(
                    'Edit Task',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: navy,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),

            _label('TASK TITLE *'),
            _textField(controller: titleController, hint: 'Task title'),

            _label('SUBJECT'),
            _textField(controller: subjectController, hint: 'Subject'),

            _label('TYPE'),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFE1E6ED),
                borderRadius: BorderRadius.circular(18),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: types.map((type) {
                    final selected = selectedType == type;

                    return GestureDetector(
                      onTap: () => setState(() => selectedType = type),
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          type,
                          style: TextStyle(
                            color: selected ? navy : textGrey,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            _label('DUE DATE'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE5EAF1)),
              ),
              child: Column(
                children: [
                  _dateTimeRow(
                    title: 'Due date',
                    value: _dateText(),
                    onTap: _pickDate,
                  ),
                  _dateTimeRow(
                    title: 'Time',
                    value: _timeText(),
                    onTap: _pickTime,
                    showDivider: true,
                  ),
                ],
              ),
            ),

            _label('NOTES'),
            _textField(
              controller: notesController,
              hint: 'Optional',
              maxLines: 5,
            ),

            const SizedBox(height: 28),

            ElevatedButton(
              onPressed: isSaving ? null : _updateTask,
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              child: isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}