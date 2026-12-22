import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/navigation_controller.dart';
import '../../controllers/teacher_controller.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/offline_banner.dart';
import '../../services/firestore_service.dart';
import '../qr/qr_scanner_screen.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _departmentController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AuthController>().profile;
    _nameController = TextEditingController(text: profile?.displayName ?? '');
    _departmentController =
        TextEditingController(text: profile?.department ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<AuthController>().updateProfile(
            displayName: _nameController.text.trim(),
            department: _departmentController.text.trim(),
          );
      if (mounted) {
        showAppSnackBar(context, 'Profile updated successfully!');
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Failed to update profile: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final user = auth.profile;
    final nav = context.watch<NavigationController>();
    final teacher = context.watch<TeacherController>();
    final firestore = context.watch<FirestoreService>();

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('User Profile'),
          leading: Navigator.canPop(context)
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(),
                )
              : null,
        ),
        body: const Center(child: Text('No active profile found.')),
      );
    }

    final isStudent = user.isStudent;
    final isTeacher = user.isTeacher;
    final isAdmin = user.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile & Settings'),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthController>().logout();
              if (context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Header card
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: isStudent
                              ? const Color(0xFF1E88E5) // Blue student avatar
                              : isTeacher
                                  ? const Color(0xFF0F4C81)
                                  : const Color(0xFFE65100),
                          child: Icon(
                            isStudent
                                ? Icons.school
                                : isTeacher
                                    ? Icons.person_pin
                                    : Icons.admin_panel_settings,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.displayName.isNotEmpty
                                    ? user.displayName
                                    : 'Campus Mitra User',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user.email,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isStudent
                                      ? Colors.blue.shade100
                                      : isTeacher
                                          ? Colors.indigo.shade100
                                          : Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  user.role,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    color: isStudent
                                        ? Colors.blue.shade900
                                        : isTeacher
                                            ? Colors.indigo.shade900
                                            : Colors.orange.shade900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Blue Student Avatar & Indoor Positioning Card (Objective 3 & 5)
                if (isStudent) ...[
                  Card(
                    color: const Color(0xFFEBF3FB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFF90CAF9)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF1E88E5),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                '3D Blue Student Avatar Status',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Color(0xFF0F4C81),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your position inside the 3D campus is represented by a Blue Avatar. '
                            'Current indoor checkpoint: ${nav.startLabel ?? nav.startNode ?? "Not Set (Scan QR)"}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.blueGrey.shade800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1E88E5),
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(140, 36),
                                ),
                                icon: const Icon(Icons.qr_code_scanner, size: 16),
                                label: const Text('Update Position QR'),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const QrScannerScreen(
                                        mode: QrScanMode.studentLocation,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              if (nav.hasStartNode)
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(80, 36),
                                  ),
                                  child: const Text('Reset'),
                                  onPressed: () {
                                    nav.setStart(nodeId: '', label: '');
                                    showAppSnackBar(
                                        context, 'Indoor position reset.');
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Teacher Privacy & Location Controls (Objective 6 & 10)
                if (isTeacher) ...[
                  Text(
                    'Teacher Location & Privacy Settings',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Hide My Live Location'),
                            subtitle: const Text(
                              'Privacy mode: students & chatbot will see status as "Hidden"',
                            ),
                            value: teacher.location?.status ==
                                AppConstants.statusHidden,
                            onChanged: (hidden) async {
                              final status = hidden
                                  ? AppConstants.statusHidden
                                  : AppConstants.statusInCollege;
                              await teacher.setStatus(user.uid, status);
                              if (mounted) {
                                showAppSnackBar(
                                  context,
                                  hidden
                                      ? 'Location is now HIDDEN.'
                                      : 'Location is now VISIBLE.',
                                );
                              }
                            },
                          ),
                          const Divider(),
                          const Text(
                            'Presence Status',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final status in [
                                AppConstants.statusInCollege,
                                AppConstants.statusNotInCollege,
                                AppConstants.statusOnLeave,
                              ])
                                ChoiceChip(
                                  label: Text(status),
                                  selected: teacher.location?.status == status,
                                  onSelected: (_) =>
                                      teacher.setStatus(user.uid, status),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.qr_code_scanner),
                            label: const Text('Scan Room QR to Check-in'),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const QrScannerScreen(
                                    mode: QrScanMode.teacherRoom,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Profile Details Edit Form
                Text(
                  'Profile Information',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Name is required'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _departmentController,
                            decoration: const InputDecoration(
                              labelText: 'Department',
                              prefixIcon: Icon(Icons.domain),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            initialValue: user.email,
                            readOnly: true,
                            decoration: const InputDecoration(
                              labelText: 'Email Address (Read-only)',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _saving ? null : _saveProfile,
                            icon: _saving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save),
                            label: const Text('Save Profile Changes'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Backend Status Card
                Card(
                  elevation: 0,
                  color: Colors.grey.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: ListTile(
                    dense: true,
                    leading: Icon(
                      firestore.isLive ? Icons.cloud_done : Icons.storage,
                      color: firestore.isLive ? Colors.green : Colors.blueGrey,
                    ),
                    title: Text(
                      firestore.isLive
                          ? 'Backend: Cloud Firestore Live'
                          : 'Backend: Embedded Campus Datastore (Virtual Device Mode)',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      'UID: ${user.uid} • All 12 project objectives supported',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
