import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CalendarTab extends StatefulWidget {
  const CalendarTab({super.key});

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime selectedDate = DateTime.now();

  final Color navy = const Color(0xFF172A46);
  final Color blue = const Color(0xFF2563EB);
  final Color bg = const Color(0xFFF4F7FB);
  final Color textGrey = const Color(0xFF6B7A90);

  CollectionReference<Map<String, dynamic>> _tasksRef() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('tasks');
  }

  String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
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

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _pickMonth() async {
    int tempYear = selectedMonth.year;
    int tempMonth = selectedMonth.month;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 5,
                      width: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Select Month',
                      style: TextStyle(
                        color: navy,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => setModalState(() => tempYear--),
                          icon: Icon(Icons.chevron_left_rounded, color: navy),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              '$tempYear',
                              style: TextStyle(
                                color: navy,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setModalState(() => tempYear++),
                          icon: Icon(Icons.chevron_right_rounded, color: navy),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 12,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 2.4,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemBuilder: (context, index) {
                        final month = index + 1;
                        final selected = tempMonth == month;

                        return GestureDetector(
                          onTap: () => setModalState(() => tempMonth = month),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? blue : const Color(0xFFF4F7FB),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                    ? blue
                                    : const Color(0xFFE5EAF1),
                              ),
                            ),
                            child: Text(
                              _monthName(month).substring(0, 3),
                              style: TextStyle(
                                color: selected ? Colors.white : navy,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            selectedMonth = DateTime(tempYear, tempMonth);
                            selectedDate = DateTime(tempYear, tempMonth, 1);
                          });
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: blue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 17),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Apply',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<DateTime> _calendarDates() {
    final firstDay = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final startOffset = firstDay.weekday % 7;
    final calendarStart = firstDay.subtract(Duration(days: startOffset));

    return List.generate(
      42,
      (index) => calendarStart.add(Duration(days: index)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final monthStart = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final monthEnd = DateTime(selectedMonth.year, selectedMonth.month + 1, 1);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _tasksRef()
              .where(
                'dueDate',
                isGreaterThanOrEqualTo: Timestamp.fromDate(monthStart),
              )
              .where(
                'dueDate',
                isLessThan: Timestamp.fromDate(monthEnd),
              )
              .orderBy('dueDate')
              .snapshots(),
          builder: (context, snapshot) {
            final tasks = snapshot.data?.docs ?? [];

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
              children: [
                GestureDetector(
                  onTap: _pickMonth,
                  child: Row(
                    children: [
                      Text(
                        '${_monthName(selectedMonth.month)} ${selectedMonth.year}',
                        style: TextStyle(
                          color: navy,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: navy,
                        size: 34,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _calendarCard(tasks),
                const SizedBox(height: 28),
                _selectedDateSection(tasks),
                const SizedBox(height: 28),
                _taskHeader(tasks.length),
                const SizedBox(height: 16),
                if (tasks.isEmpty)
                  _emptyCard()
                else
                  ...tasks.map((doc) => _monthTaskCard(doc)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _calendarCard(List<QueryDocumentSnapshot<Map<String, dynamic>>> tasks) {
    final dates = _calendarDates();
    const days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    bool hasTask(DateTime date) {
      return tasks.any((doc) {
        final task = doc.data();
        final dueDate = (task['dueDate'] as Timestamp).toDate();
        final isCompleted = task['isCompleted'] ?? false;
        return _sameDay(dueDate, date) && !isCompleted;
      });
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFE5EAF1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: days.map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: TextStyle(
                      color: textGrey,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: dates.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.86,
            ),
            itemBuilder: (context, index) {
              final date = dates[index];
              final isCurrentMonth = date.month == selectedMonth.month;
              final isSelected = _sameDay(date, selectedDate);
              final taskDot = hasTask(date);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedDate = date;
                    selectedMonth = DateTime(date.year, date.month);
                  });
                },
                child: Container(
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 38,
                        width: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? blue : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${date.day}',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : isCurrentMonth
                                    ? navy
                                    : const Color(0xFFB8C2D3),
                            fontSize: 18,
                            fontWeight: isSelected
                                ? FontWeight.w900
                                : FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 7,
                        width: 7,
                        decoration: BoxDecoration(
                          color: taskDot ? blue : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _selectedDateSection(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> tasks,
  ) {
    final selectedTasks = tasks.where((doc) {
      final task = doc.data();
      final dueDate = (task['dueDate'] as Timestamp).toDate();
      return _sameDay(dueDate, selectedDate);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tasks on ${selectedDate.day} ${_monthName(selectedDate.month)}',
          style: TextStyle(
            color: navy,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 14),
        if (selectedTasks.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE5EAF1)),
            ),
            child: Text(
              'No tasks for this date',
              style: TextStyle(
                color: textGrey,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else
          ...selectedTasks.map((doc) => _monthTaskCard(doc)),
      ],
    );
  }

  Widget _taskHeader(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Tasks in ${_monthName(selectedMonth.month)}',
          style: TextStyle(
            color: navy,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          '$count tasks',
          style: TextStyle(
            color: blue,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _monthTaskCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final task = doc.data();
    final dueDate = (task['dueDate'] as Timestamp).toDate();
    final isCompleted = task['isCompleted'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Row(
        children: [
          Container(
            height: 58,
            width: 58,
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFFEAF7EF)
                  : const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.calendar_month_rounded,
              color: isCompleted ? Colors.green : blue,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task['title'] ?? '',
                  style: TextStyle(
                    color: navy,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    decoration:
                        isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_formatTime(dueDate)} • ${task['type'] ?? 'Task'}',
                  style: TextStyle(
                    color: textGrey,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: isCompleted
                  ? Colors.green.withOpacity(0.12)
                  : blue.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isCompleted ? 'Done' : 'To Do',
              style: TextStyle(
                color: isCompleted ? Colors.green : blue,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        children: [
          Icon(Icons.event_available_rounded, size: 46, color: Colors.blue[200]),
          const SizedBox(height: 12),
          Text(
            'No tasks this month',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Your calendar is clear',
            style: TextStyle(
              color: blue,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}