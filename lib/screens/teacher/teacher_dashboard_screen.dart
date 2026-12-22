import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/teacher_controller.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/offline_banner.dart';
import '../chatbot/chatbot_screen.dart';
import '../map/campus_map_screen.dart';
import '../profile/user_profile_screen.dart';
import '../qr/qr_scanner_screen.dart';
import '../search/room_search_screen.dart';
import '../search/teacher_search_screen.dart';
import '../timetable/classroom_availability_screen.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen>
    with SingleTickerProviderStateMixin {
  String? _boundId;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.read<AuthController>().profile?.uid;
    if (uid != null && uid != _boundId) {
      _boundId = uid;
      context.read<TeacherController>().bind(uid);
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _setStatus(String status) async {
    final uid = context.read<AuthController>().profile?.uid;
    if (uid == null) return;
    try {
      await context.read<TeacherController>().setStatus(uid, status);
      if (mounted) showAppSnackBar(context, 'Status updated to $status');
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), isError: true);
    }
  }

  Future<void> _toggleLocationSharing() async {
    final uid = context.read<AuthController>().profile?.uid;
    if (uid == null) return;
    // Capture sharing value before async gap
    final controller = context.read<TeacherController>();
    try {
      await controller.toggleLocationSharing(uid);
      if (!mounted) return;
      final sharing = controller.location?.locationSharingEnabled ?? true;
      showAppSnackBar(
        context,
        sharing
            ? '✅ Location sharing ENABLED — Students can find you'
            : '🔒 Location sharing DISABLED — Your room is hidden',
      );
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), isError: true);
    }
  }

  Future<void> _scanQr() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const QrScannerScreen(mode: QrScanMode.teacherRoom),
      ),
    );
    if (result == true && mounted) {
      showAppSnackBar(context, '📍 Location updated successfully!');
    }
  }

  Color _statusColor(String? status) {
    switch (status) {
      case AppConstants.statusInCollege:
        return const Color(0xFF22C55E);
      case AppConstants.statusOnLeave:
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  IconData _statusIcon(String? status) {
    switch (status) {
      case AppConstants.statusInCollege:
        return Icons.check_circle_rounded;
      case AppConstants.statusOnLeave:
        return Icons.beach_access_rounded;
      default:
        return Icons.cancel_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().profile;
    final teacher = context.watch<TeacherController>();
    final loc = teacher.location;
    final isSharing = loc?.locationSharingEnabled ?? true;
    final isInCollege = loc?.status == AppConstants.statusInCollege;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: teacher.loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                // ── Premium SliverAppBar ──────────────────────────────
                SliverAppBar(
                  expandedHeight: 200,
                  pinned: true,
                  backgroundColor: const Color(0xFF0F4C81),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF0F4C81), Color(0xFF1E3A5F)],
                        ),
                      ),
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // Avatar & Name
                                  Row(
                                    children: [
                                      Container(
                                        width: 52,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white
                                              .withValues(alpha: 0.2),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.5),
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(Icons.school,
                                            color: Colors.white, size: 28),
                                      ),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            loc?.name ??
                                                user?.displayName ??
                                                'Teacher',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            loc?.department ??
                                                user?.department ??
                                                '',
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withValues(alpha: 0.75),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        tooltip: 'Profile & Privacy',
                                        icon: const Icon(
                                            Icons.account_circle_outlined,
                                            color: Colors.white),
                                        onPressed: () =>
                                            Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const UserProfileScreen(),
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Sign out',
                                        icon: const Icon(Icons.logout,
                                            color: Colors.white),
                                        onPressed: () async {
                                          await context
                                              .read<AuthController>()
                                              .logout();
                                          if (context.mounted) {
                                            Navigator.of(context).popUntil(
                                                (route) => route.isFirst);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              // Status pill
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _statusColor(loc?.status)
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _statusColor(loc?.status)
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _statusIcon(loc?.status),
                                      size: 14,
                                      color: _statusColor(loc?.status),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      loc?.status ??
                                          AppConstants.statusNotInCollege,
                                      style: TextStyle(
                                        color: _statusColor(loc?.status),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  title: const Text(
                    'Faculty Dashboard',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),

                // ── Content ───────────────────────────────────────────
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const OfflineBanner(),

                      // ── Location Card ─────────────────────────────
                      const _SectionHeader(title: 'My Campus Location'),
                      const SizedBox(height: 8),
                      _LocationCard(
                        loc: loc,
                        isSharing: isSharing,
                        isInCollege: isInCollege,
                        pulseAnim: _pulseAnim,
                        onScanQr: _scanQr,
                        onToggleSharing: _toggleLocationSharing,
                      ),

                      const SizedBox(height: 16),

                      // ── Status Selection ──────────────────────────
                      const _SectionHeader(title: 'My Availability Status'),
                      const SizedBox(height: 8),
                      _StatusSelector(
                        currentStatus:
                            loc?.status ?? AppConstants.statusNotInCollege,
                        onStatusSelected: _setStatus,
                      ),

                      const SizedBox(height: 16),

                      // ── Quick Navigation Tools ────────────────────
                      const _SectionHeader(title: 'Campus Tools'),
                      const SizedBox(height: 8),
                      _buildNavToolGrid(context),

                      const SizedBox(height: 24),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildNavToolGrid(BuildContext ctx) {
    final tools = [
      _NavTool(
        icon: Icons.person_search_rounded,
        label: 'Faculty Finder',
        subtitle: 'Find colleagues on campus',
        color: const Color(0xFF6366F1),
        onTap: () => Navigator.of(ctx).push(
          MaterialPageRoute(builder: (_) => const TeacherSearchScreen()),
        ),
      ),
      _NavTool(
        icon: Icons.meeting_room_rounded,
        label: 'Room Search',
        subtitle: 'Classrooms, labs & more',
        color: const Color(0xFF059669),
        onTap: () => Navigator.of(ctx).push(
          MaterialPageRoute(builder: (_) => const RoomSearchScreen()),
        ),
      ),
      _NavTool(
        icon: Icons.map_rounded,
        label: '3D Campus Map',
        subtitle: 'Navigate with AR map',
        color: const Color(0xFF0F4C81),
        onTap: () => Navigator.of(ctx).push(
          MaterialPageRoute(builder: (_) => const CampusMapScreen()),
        ),
      ),
      _NavTool(
        icon: Icons.event_available_rounded,
        label: 'Class Schedule',
        subtitle: 'Timetable & availability',
        color: const Color(0xFFF59E0B),
        onTap: () => Navigator.of(ctx).push(
          MaterialPageRoute(
            builder: (_) => const ClassroomAvailabilityScreen(),
          ),
        ),
      ),
      _NavTool(
        icon: Icons.chat_bubble_rounded,
        label: 'AI Chatbot',
        subtitle: 'Campus assistant',
        color: const Color(0xFFEC4899),
        onTap: () => Navigator.of(ctx).push(
          MaterialPageRoute(builder: (_) => const ChatbotScreen()),
        ),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.4,
      ),
      itemCount: tools.length,
      itemBuilder: (_, i) {
        final tool = tools[i];
        return InkWell(
          onTap: tool.onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: tool.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(tool.icon, color: tool.color, size: 22),
                ),
                const Spacer(),
                Text(
                  tool.label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tool.subtitle,
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 10,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: Color(0xFF1E293B),
        letterSpacing: 0.3,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.loc,
    required this.isSharing,
    required this.isInCollege,
    required this.pulseAnim,
    required this.onScanQr,
    required this.onToggleSharing,
  });

  final dynamic loc;
  final bool isSharing;
  final bool isInCollege;
  final Animation<double> pulseAnim;
  final VoidCallback onScanQr;
  final VoidCallback onToggleSharing;

  @override
  Widget build(BuildContext context) {
    final hasRoom = loc != null && (loc.currentRoomId as String).isNotEmpty;
    final roomName =
        loc?.currentRoomName != null && (loc.currentRoomName as String).isNotEmpty
            ? loc.currentRoomName as String
            : '';
    final roomId = loc?.currentRoomId as String? ?? '';
    final roomLabel = hasRoom
        ? (roomName.isNotEmpty ? '$roomName ($roomId)' : roomId)
        : 'Not checked in yet — Scan a QR to check in';
    final lastUpdated = loc?.lastUpdated as DateTime?;
    final lastUpdatedStr = lastUpdated == null
        ? 'Never'
        : DateFormat('dd MMM, HH:mm').format(lastUpdated);

    final activeSharing = isInCollege && isSharing;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: activeSharing
              ? const [Color(0xFF064E3B), Color(0xFF065F46)]
              : const [Color(0xFF1E293B), Color(0xFF334155)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (activeSharing
                    ? const Color(0xFF059669)
                    : Colors.blueGrey)
                .withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row — live indicator + label
            Row(
              children: [
                AnimatedBuilder(
                  animation: pulseAnim,
                  builder: (_, __) => Transform.scale(
                    scale: activeSharing ? pulseAnim.value : 1.0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: activeSharing
                            ? const Color(0xFF22C55E)
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  activeSharing
                      ? 'LIVE — Location Visible to Others'
                      : isInCollege
                          ? 'In Campus — Location Hidden'
                          : 'Not on Campus',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Room label
            Row(
              children: [
                const Icon(Icons.place_rounded,
                    color: Color(0xFF86EFAC), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    roomLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Last updated: $lastUpdatedStr',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 11,
              ),
            ),

            const SizedBox(height: 16),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 12),

            // Action buttons
            Row(
              children: [
                // ── Scan QR ──────────────────────────────────────────
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                    label: const Text(
                      'Scan QR',
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    onPressed: onScanQr,
                  ),
                ),
                const SizedBox(width: 10),

                // ── Share / Deny toggle ──────────────────────────────
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSharing
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF22C55E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: Icon(
                      isSharing
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      size: 18,
                    ),
                    label: Text(
                      isSharing ? 'Deny Share' : 'Share Loc.',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    onPressed: onToggleSharing,
                  ),
                ),
              ],
            ),

            // Info hint below buttons
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  isSharing ? Icons.info_outline : Icons.lock_outline,
                  size: 12,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isSharing
                        ? 'Others can see your room. Tap "Deny Share" to hide.'
                        : 'Your room is hidden. Tap "Share Loc." to be visible.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _StatusSelector extends StatelessWidget {
  const _StatusSelector({
    required this.currentStatus,
    required this.onStatusSelected,
  });

  final String currentStatus;
  final void Function(String) onStatusSelected;

  @override
  Widget build(BuildContext context) {
    final options = <_StatusOption>[
      const _StatusOption(
        label: AppConstants.statusInCollege,
        icon: Icons.location_on_rounded,
        color: Color(0xFF22C55E),
        description: 'You are on campus',
      ),
      const _StatusOption(
        label: AppConstants.statusNotInCollege,
        icon: Icons.home_rounded,
        color: Color(0xFF94A3B8),
        description: 'Away from campus',
      ),
      const _StatusOption(
        label: AppConstants.statusOnLeave,
        icon: Icons.beach_access_rounded,
        color: Color(0xFFF59E0B),
        description: 'On leave today',
      ),
    ];

    return Row(
      children: options.asMap().entries.map((entry) {
        final idx = entry.key;
        final opt = entry.value;
        return Expanded(
          child: GestureDetector(
            onTap: () => onStatusSelected(opt.label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(right: idx < options.length - 1 ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
              decoration: BoxDecoration(
                color: currentStatus == opt.label
                    ? opt.color.withValues(alpha: 0.12)
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: currentStatus == opt.label
                      ? opt.color
                      : Colors.grey.shade200,
                  width: currentStatus == opt.label ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(
                    opt.icon,
                    color: currentStatus == opt.label
                        ? opt.color
                        : Colors.grey.shade400,
                    size: 22,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    opt.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: currentStatus == opt.label
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: currentStatus == opt.label
                          ? opt.color
                          : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _StatusOption {
  const _StatusOption({
    required this.label,
    required this.icon,
    required this.color,
    required this.description,
  });
  final String label;
  final IconData icon;
  final Color color;
  final String description;
}

class _NavTool {
  const _NavTool({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
}
