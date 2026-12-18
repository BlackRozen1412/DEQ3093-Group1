import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';
import '../services/notification_service.dart';
import '../services/pdf_export_service.dart';

class TasksTab extends StatefulWidget {
  const TasksTab({super.key});

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  DateTime selectedDate = DateTime.now();

  final Color navy = const Color(0xFF172A46);
  final Color blue = const Color(0xFF2563EB);
  final Color bg = const Color(0xFFF4F7FB);
  final Color textGrey = const Color(0xFF6B7A90);

  final TextEditingController _searchController = TextEditingController();

  String searchQuery = '';
  String? highlightedTaskId;

  CollectionReference<Map<String, dynamic>> _tasksRef() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('tasks');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  DateTime _startOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday % 7));
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[month - 1];
  }

  String _formatTime(DateTime date) {
    final hour = date.hour == 0
        ? 12
        : date.hour > 12
            ? date.hour - 12
            : date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  Future<void> _openAddTask() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );
  }

  Future<void> _toggleComplete(String taskId, bool currentValue) async {
  final newValue = !currentValue;

  await _tasksRef().doc(taskId).update({
    'isCompleted': newValue,
  });

  if (newValue == true) {
    await NotificationService.cancelTaskNotifications(taskId);
  }
}

  Future<void> _deleteTask(String taskId) async {
    await _tasksRef().doc(taskId).delete();
  }

  Future<void> _exportPdf() async {
    try {
      final snap = await _tasksRef().orderBy('dueDate').get();
      final data = snap.docs.map((d) => d.data()).toList();
      await PdfExportService.exportTasks(data);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to export PDF, please try again'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _topButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 58,
        width: 58,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE5EAF1)),
        ),
        child: Icon(icon, color: blue, size: 30),
      ),
    );
  }

  Widget _searchBar() {
    return Column(
      children: [
        TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() {
              searchQuery = value.trim().toLowerCase();
            });
          },
          decoration: InputDecoration(
            hintText: 'Search task...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      setState(() {
                        _searchController.clear();
                        searchQuery = '';
                        highlightedTaskId = null;
                      });
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: const BorderSide(color: Color(0xFFE5EAF1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: const BorderSide(color: Color(0xFFE5EAF1)),
            ),
          ),
        ),

        if (searchQuery.isNotEmpty)
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _tasksRef().orderBy('dueDate').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SizedBox();
              }

              final results = snapshot.data!.docs.where((doc) {
                final task = doc.data();

                final title =
                    (task['title'] ?? '').toString().toLowerCase();
                final subject =
                    (task['subject'] ?? '').toString().toLowerCase();

                return title.contains(searchQuery) ||
                    subject.contains(searchQuery);
              }).toList();

              if (results.isEmpty) {
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5EAF1)),
                  ),
                  child: Text(
                    'No matching task found',
                    style: TextStyle(
                      color: textGrey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5EAF1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: results.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final doc = results[index];
                    final task = doc.data();
                    final dueDate = (task['dueDate'] as Timestamp).toDate();

                    return ListTile(
                      leading: Icon(Icons.task_alt_rounded, color: blue),
                      title: Text(
                        task['title'] ?? 'Untitled Task',
                        style: TextStyle(
                          color: navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(task['subject'] ?? 'No subject'),
                      onTap: () {
                        setState(() {
                          selectedDate = dueDate;
                          highlightedTaskId = doc.id;
                          _searchController.clear();
                          searchQuery = '';
                        });
                      },
                    );
                  },
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _weekCalendar(List<QueryDocumentSnapshot<Map<String, dynamic>>> tasks) {
    final start = _startOfWeek(selectedDate);
    final weekDates =
        List.generate(7, (index) => start.add(Duration(days: index)));
    const days = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

    bool hasTaskOnDate(DateTime date) {
      return tasks.any((doc) {
        final dueDate = (doc['dueDate'] as Timestamp).toDate();
        return _sameDay(dueDate, date);
      });
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE8EDF3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _smallCircleButton(
                icon: Icons.chevron_left_rounded,
                onTap: () {
                  setState(() {
                    selectedDate =
                        selectedDate.subtract(const Duration(days: 7));
                  });
                },
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${_monthName(selectedDate.month)} ${selectedDate.year}',
                      style: TextStyle(
                        color: navy,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'Week view',
                      style: TextStyle(
                        color: textGrey,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              _smallCircleButton(
                icon: Icons.chevron_right_rounded,
                onTap: () {
                  setState(() {
                    selectedDate = selectedDate.add(const Duration(days: 7));
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final date = weekDates[index];
              final selected = _sameDay(date, selectedDate);
              final hasTask = hasTaskOnDate(date);

              return GestureDetector(
                onTap: () => setState(() => selectedDate = date),
                child: Container(
                  width: 43,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    border:
                        selected ? Border.all(color: blue, width: 2) : null,
                  ),
                  child: Column(
                    children: [
                      Text(
                        days[index],
                        style: TextStyle(
                          color: selected ? blue : textGrey,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          color: selected ? blue : navy,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 7,
                        width: 7,
                        decoration: BoxDecoration(
                          color: hasTask ? blue : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _smallCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        width: 46,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Icon(icon, color: navy, size: 28),
      ),
    );
  }

  Widget _timeline(List<QueryDocumentSnapshot<Map<String, dynamic>>> tasks) {
    final dayTasks = tasks.where((doc) {
      final task = doc.data();
      final dueDate = (task['dueDate'] as Timestamp).toDate();
      return _sameDay(dueDate, selectedDate);
    }).toList();

    return Column(
      children: List.generate(24, (hour) {
        final tasksForHour = dayTasks.where((doc) {
          final dueDate = (doc['dueDate'] as Timestamp).toDate();
          return dueDate.hour == hour;
        }).toList();

        return _hourRow(hour, tasksForHour);
      }),
    );
  }

  Widget _hourRow(
    int hour,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> tasksForHour,
  ) {
    final displayHour = hour == 0
        ? '12:00 AM'
        : hour < 12
            ? '${hour.toString().padLeft(2, '0')}:00 AM'
            : hour == 12
                ? '12:00 PM'
                : '${(hour - 12).toString().padLeft(2, '0')}:00 PM';

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              displayHour,
              style: TextStyle(
                color: textGrey,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 1.5,
                  color: const Color(0xFFE0E7F0),
                ),
                const SizedBox(height: 12),
                ...tasksForHour.map((doc) {
                  final task = doc.data();
                  final dueDate = (task['dueDate'] as Timestamp).toDate();
                  final isCompleted = task['isCompleted'] ?? false;

                  return _taskCard(
                    taskId: doc.id,
                    title: task['title'] ?? '',
                    subject: task['subject'] ?? 'No subject',
                    type: task['type'] ?? 'Task',
                    notes: task['notes'] ?? '',
                    dueDate: dueDate,
                    isCompleted: isCompleted,
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _taskCard({
    required String taskId,
    required String title,
    required String subject,
    required String type,
    required String notes,
    required DateTime dueDate,
    required bool isCompleted,
  }) {
    final isHighlighted = highlightedTaskId == taskId;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFFFF7D6) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isHighlighted
              ? Colors.orange
              : isCompleted
                  ? Colors.green
                  : const Color(0xFFFFDFA8),
          width: isHighlighted ? 2 : 1.4,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _toggleComplete(taskId, isCompleted),
            child: CircleAvatar(
              radius: 20,
              backgroundColor:
                  isCompleted ? Colors.green : const Color(0xFFEFF6FF),
              child: Icon(
                isCompleted ? Icons.check_rounded : Icons.circle_outlined,
                color: isCompleted ? Colors.white : blue,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    decoration:
                        isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$subject • $type',
                  style: TextStyle(
                    color: textGrey,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (notes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      notes,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              PopupMenuButton<String>(
  icon: Icon(Icons.more_vert_rounded, color: textGrey),
  color: Colors.white,
  elevation: 8,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(18),
  ),
  onSelected: (value) async {
    if (value == 'edit') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EditTaskScreen(
            taskId: taskId,
            task: {
              'title': title,
              'subject': subject,
              'type': type,
              'notes': notes,
              'dueDate': Timestamp.fromDate(dueDate),
              'ref': _tasksRef().doc(taskId),
            },
          ),
        ),
      );
    } else if (value == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        barrierColor: Colors.black.withOpacity(0.45),
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Text(
              'Delete task?',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w900,
              ),
            ),
            content: Text(
              'This task will be permanently deleted.',
              style: TextStyle(
                color: textGrey,
                fontWeight: FontWeight.w500,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: textGrey,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Delete',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          );
        },
      );

      if (confirm == true) {
        await NotificationService.cancelTaskNotifications(taskId);
        await _deleteTask(taskId);
      }
    }
  },
  itemBuilder: (context) => [
    PopupMenuItem(
      value: 'edit',
      child: Row(
        children: [
          Icon(Icons.edit_rounded, color: blue, size: 20),
          const SizedBox(width: 12),
          Text(
            'Edit',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
    PopupMenuItem(
      value: 'delete',
      child: Row(
        children: const [
          Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
          SizedBox(width: 12),
          Text(
            'Delete',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  ],
),

                
              Row(
                children: [
                  Icon(Icons.access_time_rounded, size: 17, color: textGrey),
                  const SizedBox(width: 4),
                  Text(
                    _formatTime(dueDate),
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _tasksRef()
              .where(
                'dueDate',
                isGreaterThanOrEqualTo:
                    Timestamp.fromDate(_startOfWeek(selectedDate)),
              )
              .where(
                'dueDate',
                isLessThan: Timestamp.fromDate(
                  _startOfWeek(selectedDate).add(const Duration(days: 7)),
                ),
              )
              .orderBy('dueDate')
              .snapshots(),
          builder: (context, snapshot) {
            final tasks = snapshot.data?.docs ?? [];

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _topButton(
                      icon: Icons.picture_as_pdf,
                      onTap: _exportPdf,
                    ),
                    const SizedBox(width: 12),
                    _topButton(
                      icon: Icons.add_rounded,
                      onTap: _openAddTask,
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                _searchBar(),

                const SizedBox(height: 24),
                _weekCalendar(tasks),
                const SizedBox(height: 34),

                if (snapshot.connectionState == ConnectionState.waiting)
                  const Center(child: CircularProgressIndicator())
                else
                  _timeline(tasks),
              ],
            );
          },
        ),
      ),
    );
  }
}