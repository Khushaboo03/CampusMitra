import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/navigation_controller.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/offline_banner.dart';
import '../../models/room.dart';
import '../../models/timetable_slot.dart';
import '../../services/firestore_service.dart';
import '../map/campus_map_screen.dart';

class ClassroomAvailabilityScreen extends StatefulWidget {
  const ClassroomAvailabilityScreen({super.key, this.initialRoomId});

  final String? initialRoomId;

  @override
  State<ClassroomAvailabilityScreen> createState() =>
      _ClassroomAvailabilityScreenState();
}

class _ClassroomAvailabilityScreenState
    extends State<ClassroomAvailabilityScreen> {
  String? _selectedRoomId;
  List<Room> _rooms = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _selectedRoomId = widget.initialRoomId;
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    setState(() => _loading = true);
    try {
      final firestore = context.read<FirestoreService>();
      final rooms = await firestore.fetchRooms();
      if (mounted) {
        setState(() {
          _rooms = rooms;
          if (_selectedRoomId == null && rooms.isNotEmpty) {
            _selectedRoomId = rooms.first.roomId;
          }
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        showAppSnackBar(context, 'Failed to load rooms: $e', isError: true);
      }
    }
  }

  void _navigateToRoom(Room room) {
    final nav = context.read<NavigationController>();
    if (!nav.hasStartNode) {
      showAppAlert(
        context,
        title: 'Starting Position Needed',
        message: 'Please scan the nearest QR checkpoint first to set your start node.',
      );
      return;
    }
    nav.prepareRoute(
      destNodeId: room.unityNodeId,
      destinationLabel: room.roomName,
    );
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CampusMapScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firestore = context.watch<FirestoreService>();

    Room? currentRoom;
    if (_selectedRoomId != null) {
      for (final r in _rooms) {
        if (r.roomId == _selectedRoomId) {
          currentRoom = r;
          break;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Classroom Availability & Schedule'),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Room Selector Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Select Classroom / Lab',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _selectedRoomId,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.meeting_room),
                            ),
                            items: _rooms
                                .map(
                                  (r) => DropdownMenuItem(
                                    value: r.roomId,
                                    child: Text('${r.roomId} · ${r.roomName}'),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedRoomId = val);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Real-time Availability Card
                  if (_selectedRoomId != null)
                    FutureBuilder<ClassroomAvailability>(
                      future: firestore.checkClassroomAvailability(_selectedRoomId!),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final avail = snapshot.data;
                        if (avail == null) {
                          return const Card(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('No timetable data available.'),
                            ),
                          );
                        }

                        final isFree = avail.isAvailable;
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isFree ? Colors.green.shade400 : Colors.orange.shade400,
                              width: 2,
                            ),
                          ),
                          color: isFree
                              ? Colors.green.shade50
                              : Colors.orange.shade50,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      isFree
                                          ? Icons.check_circle_outline
                                          : Icons.do_not_disturb_on_outlined,
                                      color: isFree
                                          ? Colors.green.shade800
                                          : Colors.orange.shade900,
                                      size: 28,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        isFree
                                            ? 'AVAILABLE NOW'
                                            : 'CURRENTLY OCCUPIED',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: isFree
                                              ? Colors.green.shade900
                                              : Colors.orange.shade900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  avail.statusSummary,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isFree
                                        ? Colors.green.shade900
                                        : Colors.orange.shade900,
                                  ),
                                ),
                                if (avail.nextLectureTime != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    isFree
                                        ? 'Next session starts: ${avail.nextLectureTime}'
                                        : 'Free after: ${avail.nextLectureTime}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                if (currentRoom != null)
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF0F4C81),
                                      foregroundColor: Colors.white,
                                    ),
                                    icon: const Icon(Icons.navigation),
                                    label: Text('Navigate to ${currentRoom.roomName}'),
                                    onPressed: () => _navigateToRoom(currentRoom!),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 20),

                  // Full Schedule Stream List
                  Text(
                    'Full Day Schedule & Timetable',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),

                  if (_selectedRoomId != null)
                    StreamBuilder<List<TimetableSlot>>(
                      stream: firestore.watchTimetable(roomId: _selectedRoomId),
                      builder: (context, snapshot) {
                        final slots = snapshot.data ?? [];
                        if (slots.isEmpty) {
                          return const Card(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(
                                child: Text('No timetable sessions scheduled for this room today.'),
                              ),
                            ),
                          );
                        }

                        return Column(
                          children: slots.map((slot) {
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: slot.isOccupied
                                      ? Colors.orange.shade100
                                      : Colors.green.shade100,
                                  child: Icon(
                                    slot.isOccupied
                                        ? Icons.class_outlined
                                        : Icons.event_available,
                                    color: slot.isOccupied
                                        ? Colors.orange.shade800
                                        : Colors.green.shade800,
                                  ),
                                ),
                                title: Text(
                                  slot.subject,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  '${slot.startTime} - ${slot.endTime} • Faculty: ${slot.teacherName}',
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: slot.isOccupied
                                        ? Colors.orange.shade50
                                        : Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: slot.isOccupied
                                          ? Colors.orange.shade300
                                          : Colors.green.shade300,
                                    ),
                                  ),
                                  child: Text(
                                    slot.isOccupied ? 'Occupied' : 'Vacant',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: slot.isOccupied
                                          ? Colors.orange.shade900
                                          : Colors.green.shade900,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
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
