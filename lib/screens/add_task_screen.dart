import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final titleController = TextEditingController();
  final subjectController = TextEditingController();
  final notesController = TextEditingController();

  String selectedType = 'Assignment';
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = const TimeOfDay(hour: 23, minute: 59);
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

  Future<void> _saveTask() async {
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

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final dueDateTime = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );

      final docRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('tasks')
          .add({
        'title': titleController.text.trim(),
        'subject': subjectController.text.trim().isEmpty
            ? 'No subject'
            : subjectController.text.trim(),
        'type': selectedType,
        'dueDate': Timestamp.fromDate(dueDateTime),
        'notes': notesController.text.trim(),
        'isCompleted': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      final prefs = await SharedPreferences.getInstance();

final notificationsOn = prefs.getBool('notificationsOn') ?? true;
final reminderTime = prefs.getString('reminderTime') ?? 'Due day';

debugPrint('NOTIFICATIONS ON: $notificationsOn');
debugPrint('REMINDER TIME SETTING: $reminderTime');
debugPrint('TASK DUE TIME: $dueDateTime');

if (notificationsOn) {
  try {
    DateTime reminderDate = dueDateTime;

    if (reminderTime == '3 days before') {
      reminderDate = dueDateTime.subtract(const Duration(days: 3));
    } else if (reminderTime == '1 day before') {
      reminderDate = dueDateTime.subtract(const Duration(days: 1));
    } else {
      reminderDate = dueDateTime;
    }

    debugPrint('REMINDER SCHEDULED AT: $reminderDate');

    await NotificationService.scheduleTaskReminder(
      id: docRef.id.hashCode,
      title: 'EduTracker Reminder',
      body: '${titleController.text.trim()} is due soon',
      scheduledTime: reminderDate,
    );

    final overdueAlert = prefs.getBool('overdueAlert') ?? true;

    if (overdueAlert) {
      await NotificationService.scheduleOverdueAlert(
        id: docRef.id.hashCode + 100000,
        title: 'Task Overdue',
        body:
            '${titleController.text.trim()} is overdue. Mark as done if completed.',
        scheduledTime: dueDateTime.add(const Duration(minutes: 1)),
      );
    }
  } catch (e) {
    debugPrint('NOTIFICATION ERROR: $e');
  }
}


      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
  debugPrint('ADD TASK ERROR: $e');

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Failed to add task: $e'),
      backgroundColor: Colors.red,
    ),
  );
}
    finally {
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
        hintStyle: TextStyle(color: textGrey),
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
                  child: Column(
                    children: [
                      Text(
                        'Add New Task',
                        style: TextStyle(
                          color: navy,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Manual Entry',
                        style: TextStyle(
                          color: textGrey,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),

            _label('TASK TITLE *'),
            _textField(
              controller: titleController,
              hint: 'Task title *',
            ),

            _label('SUBJECT'),
            _textField(
              controller: subjectController,
              hint: 'Subject',
            ),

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
              onPressed: isSaving ? null : _saveTask,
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
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Add Task',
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