import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../core/widgets/offline_banner.dart';
import '../chatbot/chatbot_screen.dart';
import '../map/campus_map_screen.dart';
import '../profile/user_profile_screen.dart';
import '../qr/qr_scanner_screen.dart';
import '../search/room_search_screen.dart';
import '../search/teacher_search_screen.dart';
import '../timetable/classroom_availability_screen.dart';

class StudentDashboardScreen extends StatelessWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().profile;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        actions: [
          IconButton(
            tooltip: 'Profile & Settings',
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const UserProfileScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await context.read<AuthController>().logout();
              if (context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            icon: const Icon(Icons.logout),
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
                // Header with Blue Student Avatar (Objective 5)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome${user?.displayName.isNotEmpty == true ? ', ${user!.displayName}' : ''}',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          const Text('Smart Campus Navigation Portal'),
                        ],
                      ),
                    ),
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(0xFF1E88E5), // Blue avatar representation
                      child: Icon(Icons.school, color: Colors.white, size: 24),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Navigation options
                _ActionCard(
                  icon: Icons.qr_code_scanner,
                  title: 'Scan Current Location QR',
                  subtitle: 'Set START_NODE via indoor checkpoint QR',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const QrScannerScreen(mode: QrScanMode.studentLocation),
                    ),
                  ),
                ),
                _ActionCard(
                  icon: Icons.map,
                  title: '3D Campus Map & Navigation',
                  subtitle: 'Interactive 3D model with Blue Student Avatar',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CampusMapScreen()),
                  ),
                ),
                _ActionCard(
                  icon: Icons.meeting_room,
                  title: 'Room Search & Navigation',
                  subtitle: 'Find labs, lecture halls, and floor directions',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RoomSearchScreen()),
                  ),
                ),
                _ActionCard(
                  icon: Icons.person_search,
                  title: 'Faculty & Teacher Search',
                  subtitle: 'Find teachers and their current campus room',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const TeacherSearchScreen()),
                  ),
                ),
                _ActionCard(
                  icon: Icons.event_available,
                  title: 'Classroom Availability & Timetable',
                  subtitle: 'Check vacant lecture halls & room schedules',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ClassroomAvailabilityScreen(),
                    ),
                  ),
                ),
                _ActionCard(
                  icon: Icons.chat_bubble_outline,
                  title: 'Campus Chatbot Assistant',
                  subtitle: 'Ask room directions & live teacher presence',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ChatbotScreen()),
                  ),
                ),
                _ActionCard(
                  icon: Icons.settings,
                  title: 'User Profile & Settings',
                  subtitle: 'Avatar settings, personal details, & preferences',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const UserProfileScreen()),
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

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: const Color(0xFF0F4C81),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
