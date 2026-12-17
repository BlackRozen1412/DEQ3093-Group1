import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'settings_screen.dart';
import 'profile_screen.dart';

class HomeTab extends StatelessWidget {
  final VoidCallback onSeeAllTasks;

  const HomeTab({
    super.key,
    required this.onSeeAllTasks,
  });

  final Color navy = const Color(0xFF172A46);
  final Color blue = const Color(0xFF2563EB);
  final Color textGrey = const Color(0xFF6B7A90);

  CollectionReference<Map<String, dynamic>> _tasksRef() {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('tasks');
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.year}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.split(' ').first ??
        user?.email?.split('@').first ??
        'Student';

    final todayStart = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    final todayEnd = todayStart.add(const Duration(days: 1));

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _tasksRef().orderBy('dueDate').snapshots(),
      builder: (context, snapshot) {
        final tasks = snapshot.data?.docs ?? [];

        final todayTasks = tasks.where((doc) {
          final dueDate = (doc['dueDate'] as Timestamp).toDate();
          final isCompleted = doc['isCompleted'] ?? false;

          return dueDate
                  .isAfter(todayStart.subtract(const Duration(seconds: 1))) &&
              dueDate.isBefore(todayEnd) &&
              !isCompleted;
        }).toList();

        final upcomingTasks = tasks.where((doc) {
          final dueDate = (doc['dueDate'] as Timestamp).toDate();
          final isCompleted = doc['isCompleted'] ?? false;

          return dueDate.isAfter(todayEnd) && !isCompleted;
        }).toList();

        final upcomingTask =
            upcomingTasks.isNotEmpty ? upcomingTasks.first : null;

        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context, name),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle(
                      "Today's focus",
                      'Your most important next move, ready to open in one tap.',
                    ),
                    const SizedBox(height: 18),

                    if (todayTasks.isEmpty)
                      _emptyCard(
                        icon: Icons.wb_sunny_outlined,
                        title: 'No tasks for today',
                        subtitle: "You're all set",
                      )
                    else
                      Column(
                        children: todayTasks.map((task) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _focusCard(task),
                          );
                        }).toList(),
                      ),

                    const SizedBox(height: 32),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: _sectionTitle(
                            'Upcoming',
                            'A tighter view of your next deadlines.',
                          ),
                        ),
                        TextButton(
                          onPressed: onSeeAllTasks,
                          child: const Text(
                            'See all →',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    if (upcomingTask == null)
                      _emptyCard(
                        icon: Icons.event_note_outlined,
                        title: 'No upcoming tasks',
                        subtitle: 'Nothing due soon',
                      )
                    else
                      _upcomingCard(upcomingTask, upcomingTasks.length),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context, String name) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: Color(0xFF1B3A6B),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.white24,
                  child: Icon(
                    Icons.person,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Hello, $name',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: blue,
            fontSize: 28,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            color: textGrey,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _focusCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final task = doc.data();
    final dueDate = (task['dueDate'] as Timestamp).toDate();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFE0E7F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _statusPill('Due today', Colors.red),
          const SizedBox(height: 22),
          Text(
            task['title'] ?? '',
            style: TextStyle(
              color: navy,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${task['type'] ?? 'Task'} •',
            style: TextStyle(
              color: textGrey,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _infoPill(Icons.calendar_month_outlined, _formatDate(dueDate)),
              _infoPill(Icons.access_time_rounded, _formatTime(dueDate)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _upcomingCard(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    int count,
  ) {
    final task = doc.data();
    final dueDate = (task['dueDate'] as Timestamp).toDate();

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FA),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFE0E7F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _statusPill('$count items', blue),
          const SizedBox(height: 18),
          _statusPill(_formatDate(dueDate), blue),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatTime(dueDate),
                        style: TextStyle(
                          color: textGrey,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        task['title'] ?? '',
                        style: TextStyle(
                          color: navy,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '• ${task['type'] ?? 'Task'}',
                        style: TextStyle(
                          color: textGrey,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: textGrey, size: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 15,
        ),
      ),
    );
  }

  Widget _infoPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E7F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 19, color: textGrey),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: textGrey,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        children: [
          Icon(icon, size: 44, color: Colors.blue[200]),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: blue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}