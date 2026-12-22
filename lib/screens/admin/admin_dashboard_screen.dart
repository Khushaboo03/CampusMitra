import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../core/widgets/offline_banner.dart';
import '../chatbot/chatbot_screen.dart';
import '../map/campus_map_screen.dart';
import '../profile/user_profile_screen.dart';
import '../search/room_search_screen.dart';
import '../search/teacher_search_screen.dart';
import '../timetable/classroom_availability_screen.dart';
import 'checkpoints_crud_screen.dart';
import 'rooms_crud_screen.dart';
import 'staff_crud_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrator Dashboard'),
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
                const Text(
                  'Full Campus Management & Navigation Portal',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 16),
                _tile(
                  context,
                  Icons.meeting_room,
                  'Rooms Management (CRUD)',
                  'Add, edit, or delete campus rooms & NavMesh nodes',
                  const RoomsCrudScreen(),
                ),
                _tile(
                  context,
                  Icons.search,
                  'Room Search & Directions',
                  'Search rooms, floors & test navigation routes',
                  const RoomSearchScreen(),
                ),
                _tile(
                  context,
                  Icons.people,
                  'Staff Profiles Management (CRUD)',
                  'Manage faculty presence, privacy status & room updates',
                  const StaffCrudScreen(),
                ),
                _tile(
                  context,
                  Icons.person_search,
                  'Teacher & Faculty Directory',
                  'Search faculty members and live presence status',
                  const TeacherSearchScreen(),
                ),
                _tile(
                  context,
                  Icons.qr_code_2,
                  'QR Checkpoints Management',
                  'Manage indoor positioning QR nodes & payloads',
                  const CheckpointsCrudScreen(),
                ),
                _tile(
                  context,
                  Icons.map,
                  '3D Campus Map',
                  'View 3D architectural layout and NavMesh paths',
                  const CampusMapScreen(),
                ),
                _tile(
                  context,
                  Icons.event_available,
                  'Classroom Timetable & Availability',
                  'View lecture schedules & classroom occupancy status',
                  const ClassroomAvailabilityScreen(),
                ),
                _tile(
                  context,
                  Icons.chat_bubble_outline,
                  'Campus Chatbot Assistant',
                  'Test room and teacher queries with chatbot',
                  const ChatbotScreen(),
                ),
                _tile(
                  context,
                  Icons.person,
                  'Admin Profile & Settings',
                  'View admin account credentials and configuration',
                  const UserProfileScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Widget screen,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF0F4C81)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen)),
      ),
    );
  }
}
