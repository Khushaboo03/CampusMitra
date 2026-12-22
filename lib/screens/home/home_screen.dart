import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/navigation_controller.dart';
import '../../core/widgets/offline_banner.dart';
import '../../models/campus_location.dart';
import '../../services/location_resolver.dart';
import '../chatbot/chatbot_screen.dart';
import '../map/campus_map_screen.dart';
import '../navigation/navigation_screen.dart';
import '../profile/user_profile_screen.dart';
import '../qr/qr_scanner_screen.dart';
import '../search/room_search_screen.dart';
import '../search/teacher_search_screen.dart';
import '../student/student_dashboard_screen.dart';
import '../timetable/classroom_availability_screen.dart';

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _HomeDashboardTab(),
          CampusMapScreen(),
          ChatbotScreen(),
          UserProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _HomeDashboardTab extends StatefulWidget {
  const _HomeDashboardTab();

  @override
  State<_HomeDashboardTab> createState() => _HomeDashboardTabState();
}

class _HomeDashboardTabState extends State<_HomeDashboardTab> {
  final _searchController = TextEditingController();
  List<CampusLocation> _suggestions = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query, LocationResolver resolver) {
    if (query.trim().isEmpty) {
      setState(() => _suggestions = []);
    } else {
      setState(() {
        _suggestions = resolver.autocomplete(query);
      });
    }
  }

  void _selectLocation(CampusLocation location) {
    _searchController.clear();
    setState(() => _suggestions = []);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NavigationScreen(initialDestinationId: location.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolver = context.watch<LocationResolver>();
    final nav = context.watch<NavigationController>();
    final auth = context.watch<AuthController>();
    final user = auth.profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Campus Navigation',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Presentation Mode',
            icon: Icon(
              nav.isPresentationMode ? Icons.slideshow : Icons.slideshow_outlined,
              color: nav.isPresentationMode ? Colors.amberAccent : Colors.white,
            ),
            onPressed: () {
              nav.togglePresentationMode(!nav.isPresentationMode);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    nav.isPresentationMode
                        ? 'Presentation Mode ENABLED (Deterministic demo route loaded)'
                        : 'Presentation Mode DISABLED',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'User Profile',
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const UserProfileScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Sign out',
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
                // Search Field (Section 4)
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: '🔍 Where do you want to go?',
                        border: InputBorder.none,
                        prefixIcon: Icon(Icons.search, color: Color(0xFF0F4C81)),
                      ),
                      onChanged: (q) => _onSearchChanged(q, resolver),
                    ),
                  ),
                ),

                // Autocomplete Suggestions List
                if (_suggestions.isNotEmpty)
                  Card(
                    margin: const EdgeInsets.only(top: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: _suggestions.map((loc) {
                        return ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFEBF3FB),
                            child: Icon(Icons.room, color: Color(0xFF0F4C81)),
                          ),
                          title: Text(loc.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${loc.buildingName} • Floor ${loc.floor}'),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                          onTap: () => _selectLocation(loc),
                        );
                      }).toList(),
                    ),
                  ),

                const SizedBox(height: 24),

                // Quick Actions Title (Section 4)
                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),

                // 2x2 Quick Actions Grid
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.explore,
                        label: '🗺 Explore',
                        color: const Color(0xFF0F4C81),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const CampusMapScreen()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.navigation,
                        label: '📍 Navigate',
                        color: const Color(0xFF00897B),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const NavigationScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.smart_toy,
                        label: '🤖 Ask Assistant',
                        color: const Color(0xFF5E35B1),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ChatbotScreen()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.star,
                        label: '⭐ Favorites',
                        color: const Color(0xFFE65100),
                        onTap: () {
                          _selectLocation(
                            resolver.allLocations.firstWhere((l) => l.id == 'COMPUTER_LAB'),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Campus Services & Directory Title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Campus Services & Tools',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const StudentDashboardScreen(),
                          ),
                        );
                      },
                      child: const Text('Student Hub →', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.qr_code_scanner,
                        label: '📷 Scan QR',
                        color: const Color(0xFF1E88E5),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const QrScannerScreen(
                                mode: QrScanMode.studentLocation,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.meeting_room,
                        label: '🔍 Room Search',
                        color: const Color(0xFF6A1B9A),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RoomSearchScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.person_search,
                        label: '👨‍🏫 Faculty Search',
                        color: const Color(0xFF00695C),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const TeacherSearchScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.event_available,
                        label: '📅 Timetable',
                        color: const Color(0xFFD84315),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ClassroomAvailabilityScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // Popular Destinations Title (Section 4)
                Text(
                  'Popular Destinations',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),

                _DestinationTile(
                  icon: '📚',
                  title: 'Central Library',
                  subtitle: 'Building B • Floor 0 • Digital & Reading Room',
                  onTap: () {
                    _selectLocation(
                      resolver.allLocations.firstWhere((l) => l.id == 'LIBRARY'),
                    );
                  },
                ),
                _DestinationTile(
                  icon: '🧪',
                  title: 'Computer Laboratory 1',
                  subtitle: 'Building A • Floor 1 • CS-LAB-1',
                  onTap: () {
                    _selectLocation(
                      resolver.allLocations.firstWhere((l) => l.id == 'COMPUTER_LAB'),
                    );
                  },
                ),
                _DestinationTile(
                  icon: '🏫',
                  title: 'Main Academic Building A',
                  subtitle: 'Building A • Classrooms, Offices & Labs',
                  onTap: () {
                    _selectLocation(
                      resolver.allLocations.firstWhere((l) => l.id == 'CS_101'),
                    );
                  },
                ),
                _DestinationTile(
                  icon: '☕',
                  title: 'Campus Cafeteria & Canteen',
                  subtitle: 'Canteen Block • Dining & Refreshments',
                  onTap: () {
                    _selectLocation(
                      resolver.allLocations.firstWhere((l) => l.id == 'CANTEEN'),
                    );
                  },
                ),
                _DestinationTile(
                  icon: '🏢',
                  title: 'Administrative & Principal Office',
                  subtitle: 'Building A • Floor 0 • Admissions & Principal',
                  onTap: () {
                    _selectLocation(
                      resolver.allLocations.firstWhere((l) => l.id == 'ADMINISTRATION'),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DestinationTile extends StatelessWidget {
  const _DestinationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Text(icon, style: const TextStyle(fontSize: 26)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.navigation, size: 18, color: Color(0xFF0F4C81)),
        onTap: onTap,
      ),
    );
  }
}
