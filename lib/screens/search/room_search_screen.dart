import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/navigation_controller.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/offline_banner.dart';
import '../../models/navigation_route.dart';
import '../../models/room.dart';
import '../../services/firestore_service.dart';
import '../map/campus_map_screen.dart';
import '../timetable/classroom_availability_screen.dart';

class RoomSearchScreen extends StatefulWidget {
  const RoomSearchScreen({super.key});

  @override
  State<RoomSearchScreen> createState() => _RoomSearchScreenState();
}

class _RoomSearchScreenState extends State<RoomSearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  int? _floorFilter;
  String? _selectedRoomId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Returns a human-readable floor label for a given floor number.
  String _floorLabel(int floor) {
    if (floor == 0) return 'Ground Floor';
    return 'Floor $floor';
  }

  /// Returns the icon color for a given floor (to visually distinguish floors).
  Color _floorColor(int floor) {
    switch (floor) {
      case 0:
        return const Color(0xFF2E7D32); // green for ground
      case 1:
        return const Color(0xFF1565C0); // blue for 1st
      case 2:
        return const Color(0xFF6A1B9A); // purple for 2nd
      default:
        return const Color(0xFF0F4C81);
    }
  }

  void _navigateToRoom(Room room) {
    final nav = context.read<NavigationController>();
    if (!nav.hasStartNode) {
      showAppAlert(
        context,
        title: 'Starting Position Needed',
        message:
            'Please set your start position (scan QR or tap Quick Set on the map screen).',
      );
    }
    nav.prepareRoute(
      destNodeId: room.unityNodeId,
      destinationLabel: room.roomName,
    );
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CampusMapScreen()),
    );
  }

  void _selectRoom(Room room) {
    if (room.unityNodeId.trim().isEmpty) {
      showAppSnackBar(
        context,
        'No navigation node is configured for ${room.roomName}.',
        isError: true,
      );
      return;
    }

    setState(() {
      _selectedRoomId = room.roomId;
      _floorFilter = room.floor;
    });
    context.read<NavigationController>().prepareRoute(
          destNodeId: room.unityNodeId,
          destinationLabel: room.roomName,
        );
  }

  Future<void> _selectEnteredRoom(String value) async {
    final query = value.trim();
    if (query.isEmpty) return;

    String normalize(String text) =>
        text.replaceAll(RegExp(r'[\s\-_]'), '').toLowerCase();

    try {
      final rooms = await context.read<FirestoreService>().fetchRooms();
      if (!mounted) return;

      final normalizedQuery = normalize(query);
      Room? match;
      for (final room in rooms) {
        if (normalize(room.roomId) == normalizedQuery ||
            normalize(room.roomName) == normalizedQuery) {
          match = room;
          break;
        }
      }

      if (match == null) {
        final partialMatches = rooms.where((room) {
          return normalize(room.roomId).contains(normalizedQuery) ||
              normalize(room.roomName).contains(normalizedQuery);
        }).toList();
        if (partialMatches.length == 1) {
          match = partialMatches.single;
        } else if (partialMatches.length > 1) {
          showAppSnackBar(
            context,
            'More than one room matches. Select a room from the results.',
            isError: true,
          );
          return;
        }
      }

      if (match == null) {
        showAppSnackBar(context, 'No room matches "$query".', isError: true);
        return;
      }

      _selectRoom(match);
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Could not find that room: $e', isError: true);
      }
    }
  }

  Widget _buildDirectionsPreview(Room room, NavigationRoute? route) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      color: const Color(0xFFF7FAFD),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Directions to ${room.roomName}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F4C81),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${room.roomId} · ${_floorLabel(room.floor)} · ${room.department}',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
            ),
            if (route != null) ...[
              const SizedBox(height: 8),
              Text(
                'Route floors: ${route.floors.map(_floorLabel).join(' → ')}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (route.instructions.isNotEmpty) ...[
                const SizedBox(height: 6),
                for (int i = 0; i < route.instructions.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      '${i + 1}. ${route.instructions[i]}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firestore = context.watch<FirestoreService>();
    final navigation = context.watch<NavigationController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Room Search'),
      ),
      body: Column(
        children: [
          const OfflineBanner(),

          // Search Box & Filters
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search room id, name or dept…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (v) =>
                      setState(() => _query = v.trim().toLowerCase()),
                  onSubmitted: _selectEnteredRoom,
                ),
                const SizedBox(height: 10),

                // ── Dynamic floor chips built from live room data ──────────
                StreamBuilder<List<Room>>(
                  stream: firestore.watchRooms(),
                  builder: (context, snapshot) {
                    // Collect the distinct sorted floor numbers from data.
                    final allRooms = snapshot.data ?? [];
                    final floors = allRooms.map((r) => r.floor).toSet().toList()
                      ..sort();

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          const Text(
                            'Floor:',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(width: 8),
                          // "All Floors" chip
                          ChoiceChip(
                            label: const Text('All Floors'),
                            selected: _floorFilter == null,
                            selectedColor:
                                const Color(0xFF0F4C81).withValues(alpha: 0.15),
                            onSelected: (_) =>
                                setState(() => _floorFilter = null),
                          ),
                          // One chip per distinct floor found in room data
                          for (final floor in floors) ...[
                            const SizedBox(width: 8),
                            ChoiceChip(
                              avatar: _floorFilter == floor
                                  ? null
                                  : Icon(
                                      Icons.layers,
                                      size: 16,
                                      color: _floorColor(floor),
                                    ),
                              label: Text(_floorLabel(floor)),
                              selected: _floorFilter == floor,
                              selectedColor:
                                  _floorColor(floor).withValues(alpha: 0.15),
                              onSelected: (_) =>
                                  setState(() => _floorFilter = floor),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // ── Room List ─────────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<List<Room>>(
              stream: firestore.watchRooms(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final rooms = snapshot.data ?? [];

                // Apply text search + floor filter
                final filtered = rooms.where((r) {
                  // Normalize query: strip spaces & dashes for fuzzy matching
                  final qNorm =
                      _query.replaceAll(RegExp(r'[\s\-_]'), '').toLowerCase();
                  final idNorm =
                      r.roomId.replaceAll(RegExp(r'[\s\-_]'), '').toLowerCase();
                  final nameNorm = r.roomName
                      .replaceAll(RegExp(r'[\s\-_]'), '')
                      .toLowerCase();
                  final deptNorm = r.department
                      .replaceAll(RegExp(r'[\s\-_]'), '')
                      .toLowerCase();

                  final matchQuery = _query.isEmpty ||
                      r.roomId.toLowerCase().contains(_query) ||
                      r.roomName.toLowerCase().contains(_query) ||
                      r.department.toLowerCase().contains(_query) ||
                      idNorm.contains(qNorm) ||
                      nameNorm.contains(qNorm) ||
                      deptNorm.contains(qNorm);

                  final matchFloor =
                      _floorFilter == null || r.floor == _floorFilter;

                  return matchQuery && matchFloor;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off,
                            size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          _query.isEmpty
                              ? 'No rooms on this floor'
                              : 'No rooms match "$_query"',
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 16),
                        ),
                        if (_floorFilter != null) ...[
                          const SizedBox(height: 6),
                          TextButton.icon(
                            icon: const Icon(Icons.layers_clear),
                            label: const Text('Clear floor filter'),
                            onPressed: () =>
                                setState(() => _floorFilter = null),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                // Group by floor for sectioned display
                final Map<int, List<Room>> byFloor = {};
                for (final r in filtered) {
                  byFloor.putIfAbsent(r.floor, () => []).add(r);
                }
                final sortedFloors = byFloor.keys.toList()..sort();

                // Build a flat list: [header, room, room, header, room, …]
                final items = <_ListItem>[];
                for (final floor in sortedFloors) {
                  items.add(_FloorHeader(floor, _floorLabel(floor),
                      _floorColor(floor), byFloor[floor]!.length));
                  for (final room in byFloor[floor]!) {
                    items.add(_RoomItem(room));
                  }
                }

                Room? selectedRoom;
                for (final room in rooms) {
                  if (room.roomId == _selectedRoomId) {
                    selectedRoom = room;
                    break;
                  }
                }

                return Column(
                  children: [
                    if (selectedRoom != null)
                      _buildDirectionsPreview(
                        selectedRoom,
                        navigation.currentRoute,
                      ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];

                          // ── Floor section header ───────────────────────────────
                          if (item is _FloorHeader) {
                            return Padding(
                              padding:
                                  const EdgeInsets.only(top: 12, bottom: 4),
                              child: Row(
                                children: [
                                  Icon(Icons.layers,
                                      size: 18, color: item.color),
                                  const SizedBox(width: 6),
                                  Text(
                                    item.label,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: item.color,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: item.color.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '${item.count} room${item.count != 1 ? 's' : ''}',
                                      style: TextStyle(
                                          fontSize: 11, color: item.color),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          // ── Room card ─────────────────────────────────────────
                          final room = (item as _RoomItem).room;
                          final floorColor = _floorColor(room.floor);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                  color: floorColor.withValues(alpha: 0.25),
                                  width: 1),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: floorColor,
                                        child: const Icon(
                                          Icons.meeting_room,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              room.roomName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${room.roomId}  •  ${_floorLabel(room.floor)}  •  ${room.department}',
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(
                                          color:
                                              floorColor.withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          room.unityNodeId,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: floorColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      icon: const Icon(Icons.directions,
                                          size: 16),
                                      label: const Text('Show directions'),
                                      onPressed: () => _selectRoom(room),
                                    ),
                                  ),
                                  const Divider(height: 20),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        icon: const Icon(Icons.event_available,
                                            size: 16),
                                        label: const Text('Timetable'),
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  ClassroomAvailabilityScreen(
                                                initialRoomId: room.roomId,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: floorColor,
                                          foregroundColor: Colors.white,
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        icon: const Icon(Icons.navigation,
                                            size: 16),
                                        label: const Text('Navigate'),
                                        onPressed: () => _navigateToRoom(room),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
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

// ── Private helper types for the flat list items ───────────────────────────────

abstract class _ListItem {}

class _FloorHeader extends _ListItem {
  _FloorHeader(this.floor, this.label, this.color, this.count);
  final int floor;
  final String label;
  final Color color;
  final int count;
}

class _RoomItem extends _ListItem {
  _RoomItem(this.room);
  final Room room;
}
