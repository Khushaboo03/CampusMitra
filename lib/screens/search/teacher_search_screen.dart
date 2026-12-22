import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../controllers/navigation_controller.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/offline_banner.dart';
import '../../models/teacher_location.dart';
import '../../services/firestore_service.dart';
import '../map/campus_map_screen.dart';

enum _FilterTab { all, available, unavailable }

class TeacherSearchScreen extends StatefulWidget {
  const TeacherSearchScreen({super.key});

  @override
  State<TeacherSearchScreen> createState() => _TeacherSearchScreenState();
}

class _TeacherSearchScreenState extends State<TeacherSearchScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  String _query = '';
  _FilterTab _tab = _FilterTab.all;
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) {
        setState(() => _tab = _FilterTab.values[_tabCtrl.index]);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  List<TeacherLocation> _filter(List<TeacherLocation> all) {
    var list = all;

    // Text search
    if (_query.isNotEmpty) {
      list = list
          .where((t) =>
              t.name.toLowerCase().contains(_query) ||
              t.department.toLowerCase().contains(_query))
          .toList();
    }

    // Tab filter
    switch (_tab) {
      case _FilterTab.available:
        list = list.where((t) => t.isAvailableAndSharing).toList();
        break;
      case _FilterTab.unavailable:
        list = list.where((t) => !t.isAvailableAndSharing).toList();
        break;
      case _FilterTab.all:
        break;
    }

    // Sort: available first, then alphabetical
    list.sort((a, b) {
      if (a.isAvailableAndSharing && !b.isAvailableAndSharing) return -1;
      if (!a.isAvailableAndSharing && b.isAvailableAndSharing) return 1;
      return a.name.compareTo(b.name);
    });

    return list;
  }

  Future<void> _navigateToTeacher(TeacherLocation teacher) async {
    if (!teacher.locationSharingEnabled) {
      showAppAlert(
        context,
        title: 'Location Sharing Off',
        message:
            '${teacher.name} has chosen not to share their location at this time.',
      );
      return;
    }
    if (!teacher.isInCampus) {
      showAppAlert(
        context,
        title: 'Not on Campus',
        message: '${teacher.name} is currently ${teacher.status}.',
      );
      return;
    }
    if (teacher.currentRoomId.isEmpty) {
      showAppSnackBar(
        context,
        '${teacher.name} has not scanned a room QR yet.',
        isError: true,
      );
      return;
    }

    final nav = context.read<NavigationController>();
    final firestore = context.read<FirestoreService>();
    final room = await firestore.fetchRoomByRoomId(teacher.currentRoomId);
    final targetNode = room?.unityNodeId ?? 'Node_${teacher.currentRoomId}';
    final targetLabel = room?.roomName ?? teacher.currentRoomId;

    if (!nav.hasStartNode) {
      if (mounted) {
        showAppAlert(
          context,
          title: 'Starting Position Needed',
          message:
              'Scan your nearest campus QR code first to set your starting point.',
        );
      }
    }

    nav.prepareRoute(
      destNodeId: targetNode,
      destinationLabel: '${teacher.name} ($targetLabel)',
    );

    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CampusMapScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final firestore = context.watch<FirestoreService>();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F4C81),
        foregroundColor: Colors.white,
        title: const Text(
          'Faculty & Staff Finder',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(92),
          child: Column(
            children: [
              // Search box
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search by name or department…',
                    hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6)),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear,
                                color: Colors.white70),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onChanged: (v) =>
                      setState(() => _query = v.trim().toLowerCase()),
                ),
              ),
              // Tab bar
              TabBar(
                controller: _tabCtrl,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 12),
                tabs: const [
                  Tab(text: 'All Faculty'),
                  Tab(text: '✅ Available'),
                  Tab(text: '⛔ Unavailable'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: StreamBuilder<List<TeacherLocation>>(
              stream: firestore.watchTeachers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF0F4C81)),
                  );
                }

                final all = snapshot.data ?? [];
                final filtered = _filter(all);
                final availableCount =
                    all.where((t) => t.isAvailableAndSharing).length;
                final unavailableCount = all.length - availableCount;

                return Column(
                  children: [
                    _StatsStrip(
                      total: all.length,
                      available: availableCount,
                      unavailable: unavailableCount,
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? _EmptyState(query: _query, tab: _tab)
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                  16, 8, 16, 24),
                              itemCount: filtered.length,
                              itemBuilder: (_, index) => _TeacherCard(
                                teacher: filtered[index],
                                onNavigate: () =>
                                    _navigateToTeacher(filtered[index]),
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _StatsStrip extends StatelessWidget {
  const _StatsStrip({
    required this.total,
    required this.available,
    required this.unavailable,
  });

  final int total;
  final int available;
  final int unavailable;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Row(
        children: [
          _StatChip(
            label: '$total Total',
            icon: Icons.people_rounded,
            color: const Color(0xFF0F4C81),
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: '$available Available',
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF22C55E),
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: '$unavailable Unavailable',
            icon: Icons.cancel_rounded,
            color: const Color(0xFFEF4444),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.icon,
    required this.color,
  });
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _TeacherCard extends StatelessWidget {
  const _TeacherCard({
    required this.teacher,
    required this.onNavigate,
  });

  final TeacherLocation teacher;
  final VoidCallback onNavigate;

  Color get _badgeColor {
    if (teacher.isAvailableAndSharing) {
      return const Color(0xFF22C55E);
    }
    if (!teacher.locationSharingEnabled && teacher.isInCampus) {
      return const Color(0xFF8B5CF6);
    }
    switch (teacher.status) {
      case AppConstants.statusOnLeave:
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  String get _badgeLabel {
    if (teacher.isAvailableAndSharing) {
      return 'Available';
    }
    if (!teacher.locationSharingEnabled && teacher.isInCampus) {
      return 'Location Hidden';
    }
    switch (teacher.status) {
      case AppConstants.statusInCollege:
        return teacher.currentRoomId.isEmpty
            ? 'No Check-In Yet'
            : 'In College';
      case AppConstants.statusOnLeave:
        return 'On Leave';
      case AppConstants.statusNotInCollege:
        return 'Not in Campus';
      default:
        return teacher.status;
    }
  }

  IconData get _badgeIcon {
    if (teacher.isAvailableAndSharing) {
      return Icons.check_circle_rounded;
    }
    if (!teacher.locationSharingEnabled && teacher.isInCampus) {
      return Icons.lock_rounded;
    }
    switch (teacher.status) {
      case AppConstants.statusOnLeave:
        return Icons.beach_access_rounded;
      case AppConstants.statusNotInCollege:
        return Icons.home_rounded;
      default:
        return Icons.help_rounded;
    }
  }

  String get _locationText {
    if (!teacher.locationSharingEnabled && teacher.isInCampus) {
      return 'Location sharing disabled by faculty';
    }
    if (!teacher.isInCampus) {
      return teacher.status == AppConstants.statusOnLeave
          ? 'Faculty is on leave today'
          : 'Faculty is not on campus';
    }
    if (teacher.currentRoomId.isEmpty) {
      return 'Checked in but room not scanned yet';
    }
    final roomName = teacher.currentRoomName.isNotEmpty
        ? teacher.currentRoomName
        : teacher.currentRoomId;
    return '📍 $roomName (${teacher.currentRoomId})';
  }

  @override
  Widget build(BuildContext context) {
    final canNavigate = teacher.isAvailableAndSharing;
    final lastUpdated = teacher.lastUpdated;
    final lastUpdatedStr =
        lastUpdated != null ? DateFormat('HH:mm').format(lastUpdated) : '';
    final badgeColor = _badgeColor;
    final isPrivacyHidden =
        !teacher.locationSharingEnabled && teacher.isInCampus;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: canNavigate
              ? const Color(0xFF22C55E).withValues(alpha: 0.35)
              : Colors.grey.shade200,
          width: canNavigate ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            // ── Top Row: Avatar + Name + Badge ──────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar with initial
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0F4C81), Color(0xFF1E3A5F)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      teacher.name.isNotEmpty
                          ? teacher.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Name & Department
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teacher.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        teacher.department,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: badgeColor.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_badgeIcon, size: 11, color: badgeColor),
                      const SizedBox(width: 4),
                      Text(
                        _badgeLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: badgeColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ── Location Row ─────────────────────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: canNavigate
                    ? const Color(0xFFDCFCE7)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    canNavigate
                        ? Icons.place_rounded
                        : Icons.visibility_off_rounded,
                    size: 15,
                    color: canNavigate
                        ? const Color(0xFF16A34A)
                        : Colors.grey.shade400,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _locationText,
                      style: TextStyle(
                        fontSize: 12,
                        color: canNavigate
                            ? const Color(0xFF166534)
                            : Colors.grey.shade500,
                        fontStyle: canNavigate
                            ? FontStyle.normal
                            : FontStyle.italic,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (lastUpdatedStr.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Text(
                      lastUpdatedStr,
                      style: TextStyle(
                          fontSize: 10, color: Colors.grey.shade400),
                    ),
                  ],
                ],
              ),
            ),

            // ── Navigate Button (only when available) ────────────────
            if (canNavigate) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F4C81),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.navigation_rounded, size: 16),
                  label: const Text(
                    'Navigate to This Faculty',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  onPressed: onNavigate,
                ),
              ),
            ],

            // ── Privacy notice (in campus but sharing off) ────────────
            if (isPrivacyHidden) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F3FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color:
                          const Color(0xFF8B5CF6).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 14, color: Color(0xFF7C3AED)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'This faculty has disabled location sharing.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.purple.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.query, required this.tab});

  final String query;
  final _FilterTab tab;

  @override
  Widget build(BuildContext context) {
    final isAvailableTab = tab == _FilterTab.available;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isAvailableTab
                  ? Icons.sentiment_dissatisfied_rounded
                  : Icons.person_search_rounded,
              size: 72,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              isAvailableTab
                  ? 'No faculty available right now'
                  : query.isNotEmpty
                      ? 'No faculty matching "$query"'
                      : 'No faculty found',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
            if (tab != _FilterTab.all) ...[
              const SizedBox(height: 8),
              Text(
                'Try switching to "All Faculty" tab',
                style:
                    TextStyle(fontSize: 13, color: Colors.grey.shade400),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
