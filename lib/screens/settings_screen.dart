import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsOn = true;
  bool overdueAlert = true;
  String reminderTime = '1 day before';

  final Color navy = const Color(0xFF172A46);
  final Color textGrey = const Color(0xFF6B7A90);

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      notificationsOn = prefs.getBool('notificationsOn') ?? true;
      overdueAlert = prefs.getBool('overdueAlert') ?? true;
      reminderTime = prefs.getString('reminderTime') ?? '1 day before';
    });
  }

  Future<void> _saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  void _showReminderOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) {
        final options = ['3 days before', '1 day before', 'Due day'];

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Task Reminder',
                style: TextStyle(
                  color: navy,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              ...options.map(
                (option) => ListTile(
                  title: Text(option),
                  trailing: reminderTime == option
                      ? Icon(Icons.check, color: navy)
                      : null,
                  onTap: () async {
                    setState(() => reminderTime = option);
                    await _saveString('reminderTime', option);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Log Out',
                  style: TextStyle(
                    color: navy,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Are you sure you want to log out of your EduTracker account?',
                  style: TextStyle(
                    color: textGrey,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE5EAF1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: textGrey,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(dialogContext);
                          Navigator.of(context).popUntil((route) => route.isFirst);

                          await GoogleSignIn.instance.signOut();
                          await FirebaseAuth.instance.signOut();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Log Out',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Delete Account',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'This action cannot be undone. You may need to log in again before deleting your account.',
                  style: TextStyle(
                    color: textGrey,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE5EAF1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: textGrey,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(dialogContext);

                          try {
                            await FirebaseAuth.instance.currentUser?.delete();
                            await GoogleSignIn.instance.signOut();
                          } on FirebaseAuthException {
                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please log in again before deleting your account',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Delete',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10, top: 26),
      child: Text(
        title,
        style: TextStyle(
          color: textGrey,
          fontSize: 14,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _settingsCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(children: children),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    bool isDanger = false,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      leading: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: iconColor, size: 24),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDanger ? Colors.red : navy,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              style: TextStyle(
                color: textGrey,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
      trailing: trailing ??
          Icon(
            Icons.chevron_right_rounded,
            color: textGrey,
            size: 28,
          ),
      onTap: onTap,
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.only(left: 78),
      child: Divider(height: 1, color: Color(0xFFE8EDF3)),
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
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                label: const Text('Back'),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Settings',
              style: TextStyle(
                color: navy,
                fontSize: 40,
                fontWeight: FontWeight.w900,
              ),
            ),
            _sectionTitle('PREFERENCES'),
            _settingsCard(
              children: [
                _settingsTile(
                  icon: Icons.notifications_rounded,
                  iconColor: Colors.white,
                  iconBg: const Color(0xFFFF3B5F),
                  title: 'Notifications',
                  subtitle: notificationsOn ? 'On' : 'Off',
                  trailing: Switch(
                    value: notificationsOn,
                    onChanged: (value) async {
                      setState(() => notificationsOn = value);
                      await _saveBool('notificationsOn', value);
                    },
                  ),
                ),
                _divider(),
                _settingsTile(
                  icon: Icons.alarm_rounded,
                  iconColor: Colors.white,
                  iconBg: const Color(0xFFFF9F0A),
                  title: 'Task reminder',
                  subtitle: reminderTime,
                  onTap: _showReminderOptions,
                ),
                _divider(),
                _settingsTile(
                  icon: Icons.warning_rounded,
                  iconColor: Colors.white,
                  iconBg: const Color(0xFFFF6B35),
                  title: 'Overdue alert',
                  subtitle: overdueAlert ? 'On' : 'Off',
                  trailing: Switch(
                    value: overdueAlert,
                    onChanged: (value) async {
                      setState(() => overdueAlert = value);
                      await _saveBool('overdueAlert', value);
                    },
                  ),
                ),
                _divider(),
                _settingsTile(
                  icon: Icons.notifications_active_rounded,
                  iconColor: Colors.white,
                  iconBg: Colors.blue,
                  title: 'Test Scheduled Notification',
                  subtitle: 'Show after 10 seconds',
                  onTap: () async {
                    await NotificationService.scheduleTestNotification();

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Notification scheduled in 10 seconds'),
                      ),
                    );
                  },
                ),
              ],
            ),
            _sectionTitle('ACCOUNT'),
            _settingsCard(
              children: [
                _settingsTile(
                  icon: Icons.logout_rounded,
                  iconColor: Colors.white,
                  iconBg: const Color(0xFF64748B),
                  title: 'Log Out',
                  onTap: _showLogoutDialog,
                ),
                _divider(),
                _settingsTile(
                  icon: Icons.delete_forever_rounded,
                  iconColor: Colors.white,
                  iconBg: Colors.red,
                  title: 'Delete Account',
                  isDanger: true,
                  onTap: _showDeleteAccountDialog,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}