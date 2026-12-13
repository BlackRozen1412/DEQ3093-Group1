import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Color navy = const Color(0xFF172A46);
  final Color blue = const Color(0xFF2563EB);
  final Color bg = const Color(0xFFF4F7FB);
  final Color textGrey = const Color(0xFF6B7A90);
  final Color orange = const Color(0xFFF59E0B);

  String? profileImagePath;

  User? get user => FirebaseAuth.instance.currentUser;

  DocumentReference<Map<String, dynamic>> get profileRef {
    return FirebaseFirestore.instance.collection('users').doc(user!.uid);
  }

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      profileImagePath = prefs.getString('profileImagePath');
    });
  }

  Future<void> _saveProfileImage(XFile pickedFile) async {
    final appDir = await getApplicationDocumentsDirectory();

    final savedImage = File('${appDir.path}/profile_picture_${user!.uid}.jpg');

    await File(pickedFile.path).copy(savedImage.path);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profileImagePath', savedImage.path);

    setState(() {
      profileImagePath = savedImage.path;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();

    final pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 75,
    );

    if (pickedFile != null) {
      await _saveProfileImage(pickedFile);
    }
  }

  Future<void> _removeProfileImage() async {
    final prefs = await SharedPreferences.getInstance();

    if (profileImagePath != null) {
      final file = File(profileImagePath!);
      if (await file.exists()) {
        await file.delete();
      }
    }

    await prefs.remove('profileImagePath');

    setState(() {
      profileImagePath = null;
    });
  }

  void _showProfileImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(30),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Profile Picture',
                  style: TextStyle(
                    color: navy,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 18),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: blue.withOpacity(0.12),
                    child: Icon(Icons.photo_library_rounded, color: blue),
                  ),
                  title: Text(
                    'Choose from Gallery',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: orange.withOpacity(0.15),
                    child: Icon(Icons.camera_alt_rounded, color: orange),
                  ),
                  title: Text(
                    'Take Photo',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                if (profileImagePath != null)
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFE7E7),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.red,
                      ),
                    ),
                    title: const Text(
                      'Remove Photo',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _removeProfileImage();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _initials(String name) {
    if (name.trim().isEmpty) return 'NA';

    final words = name.trim().split(' ');
    if (words.length == 1) {
      return words.first.substring(0, 1).toUpperCase();
    }

    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  Future<void> _editField({
    required String title,
    required String field,
    required String currentValue,
  }) async {
    final controller = TextEditingController(
      text: currentValue == '-' ? '' : currentValue,
    );

    final result = await showDialog<String>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit ${title.toLowerCase()}',
                  style: TextStyle(
                    color: navy,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Update your $title information',
                  style: TextStyle(
                    color: textGrey,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Enter $title',
                    filled: true,
                    fillColor: const Color(0xFFF4F7FB),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 18,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: Color(0xFFE5EAF1),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: Color(0xFFE5EAF1),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: blue,
                        width: 1.8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 14,
                        ),
                        side: const BorderSide(
                          color: Color(0xFFE5EAF1),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: textGrey,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, controller.text.trim());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: blue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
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

    if (result != null) {
      await profileRef.set({
        field: result.isEmpty ? '-' : result,
      }, SetOptions(merge: true));
    }
  }

  Future<void> _selectStudyMode() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.55),
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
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
                  'Select study mode',
                  style: TextStyle(
                    color: navy,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose your study mode.',
                  style: TextStyle(
                    color: textGrey,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),
                _studyModeButton(
                  text: 'Part Time',
                  onTap: () => Navigator.pop(context, 'Part Time'),
                ),
                const SizedBox(height: 12),
                _studyModeButton(
                  text: 'Full Time',
                  onTap: () => Navigator.pop(context, 'Full Time'),
                ),
                const SizedBox(height: 12),
                _studyModeButton(
                  text: 'Cancel',
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (result != null) {
      await profileRef.set({
        'studyMode': result,
      }, SetOptions(merge: true));
    }
  }

  Widget _studyModeButton({
    required String text,
    required VoidCallback onTap,
  }) {
    final isCancel = text == 'Cancel';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        decoration: BoxDecoration(
          color: isCancel ? Colors.white : const Color(0xFFF4F7FB),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFE5EAF1),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isCancel ? textGrey : navy,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _profileHeader(Map<String, dynamic> data) {
    final name = data['name'] ?? user?.displayName ?? 'Nurul Ain';
    final program = data['primaryProgram'] ?? '-';

    final hasLocalImage =
        profileImagePath != null && File(profileImagePath!).existsSync();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: _showProfileImageOptions,
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 64,
                  backgroundColor: Colors.white,
                  backgroundImage:
                      hasLocalImage ? FileImage(File(profileImagePath!)) : null,
                  child: hasLocalImage
                      ? null
                      : Text(
                          _initials(name),
                          style: TextStyle(
                            color: navy,
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                ),
                Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    color: orange,
                    shape: BoxShape.circle,
                    border: Border.all(color: navy, width: 4),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: Colors.black,
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          GestureDetector(
            onTap: () => _editField(
              title: 'Name',
              field: 'name',
              currentValue: name,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    name.toString().toLowerCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.edit_outlined,
                  color: Color(0xFFCBD5E1),
                  size: 28,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => _editField(
              title: 'Primary Program',
              field: 'primaryProgram',
              currentValue: program,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    program,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.edit_outlined,
                  color: Color(0xFFCBD5E1),
                  size: 22,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 14),
      child: Text(
        title,
        style: TextStyle(
          color: textGrey,
          fontSize: 15,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _infoCard(Map<String, dynamic> data) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        children: [
          _infoRow(
            title: 'EMAIL',
            value: user?.email ?? '-',
            field: 'email',
            editable: false,
          ),
          _divider(),
          _infoRow(
            title: 'STUDENT ID',
            value: data['studentId'] ?? '-',
            field: 'studentId',
          ),
          _divider(),
          _infoRow(
            title: 'PRIMARY PROGRAM',
            value: data['primaryProgram'] ?? '-',
            field: 'primaryProgram',
          ),
          _divider(),
          _infoRow(
            title: 'CAMPUS',
            value: data['campus'] ?? '-',
            field: 'campus',
          ),
          _divider(),
          _infoRow(
            title: 'FACULTY',
            value: data['faculty'] ?? '-',
            field: 'faculty',
          ),
          _divider(),
          _infoRow(
            title: 'SEMESTER',
            value: data['semester'] ?? '-',
            field: 'semester',
          ),
          _divider(),
          _infoRow(
            title: 'STUDY MODE',
            value: data['studyMode'] ?? '-',
            field: 'studyMode',
            customOnTap: _selectStudyMode,
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required String title,
    required String value,
    required String field,
    bool editable = true,
    VoidCallback? customOnTap,
  }) {
    return InkWell(
      onTap: editable
          ? customOnTap ??
              () => _editField(
                    title: title,
                    field: field,
                    currentValue: value,
                  )
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: navy,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textGrey,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (editable) ...[
              const SizedBox(width: 12),
              Icon(
                Icons.edit_outlined,
                color: textGrey,
                size: 22,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _semesterProgress(Map<String, dynamic> data) {
    final currentSemesterText = data['semester'] ?? '1';
    int currentSemester = int.tryParse(currentSemesterText.toString()) ?? 1;

    if (currentSemester < 1) currentSemester = 1;
    if (currentSemester > 8) currentSemester = 8;

    final progress = currentSemester / 8;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SEMESTER PROGRESS',
            style: TextStyle(
              color: navy,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Semester $currentSemester of 8',
            style: TextStyle(
              color: textGrey,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: const Color(0xFFE5EAF1),
              color: blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFEAECEF),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: profileRef.snapshots(),
          builder: (context, snapshot) {
            final data = snapshot.data?.data() ?? {};

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 40),
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Row(
                    children: [
                      Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: blue,
                        size: 24,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Back',
                        style: TextStyle(
                          color: blue,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                _profileHeader(data),
                const SizedBox(height: 34),
                _sectionTitle('ACADEMIC INFO'),
                _infoCard(data),
                const SizedBox(height: 24),
                _sectionTitle('PROGRESS'),
                _semesterProgress(data),
              ],
            );
          },
        ),
      ),
    );
  }
}