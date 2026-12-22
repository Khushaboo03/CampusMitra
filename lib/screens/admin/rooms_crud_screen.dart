import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/offline_banner.dart';
import '../../models/room.dart';
import '../../services/firestore_service.dart';

class RoomsCrudScreen extends StatelessWidget {
  const RoomsCrudScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Rooms')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context, null),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: StreamBuilder(
              stream: firestore.watchRooms(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Failed to load rooms: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final rooms = snapshot.data!;
                if (rooms.isEmpty) {
                  return const Center(child: Text('No rooms yet. Tap + to add one.'));
                }
                return ListView.builder(
                  itemCount: rooms.length,
                  itemBuilder: (context, i) {
                    final room = rooms[i];
                    return ListTile(
                      title: Text('${room.roomId} · ${room.roomName}'),
                      subtitle: Text(
                        '${room.department} · Floor ${room.floor} · ${room.unityNodeId}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          try {
                            await firestore.deleteRoom(room.id);
                          } catch (e) {
                            if (context.mounted) {
                              showAppSnackBar(context, e.toString(), isError: true);
                            }
                          }
                        },
                      ),
                      onTap: () => _edit(context, room),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _edit(BuildContext context, Room? existing) async {
    final roomId = TextEditingController(text: existing?.roomId);
    final roomName = TextEditingController(text: existing?.roomName);
    final dept = TextEditingController(text: existing?.department);
    final floor = TextEditingController(text: existing?.floor.toString() ?? '1');
    final node = TextEditingController(text: existing?.unityNodeId);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add room' : 'Edit room'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: roomId, decoration: const InputDecoration(labelText: 'room_id')),
              TextField(controller: roomName, decoration: const InputDecoration(labelText: 'room_name')),
              TextField(controller: dept, decoration: const InputDecoration(labelText: 'department')),
              TextField(
                controller: floor,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'floor'),
              ),
              TextField(
                controller: node,
                decoration: const InputDecoration(labelText: 'unity_node_id'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );
    if (saved != true || !context.mounted) return;
    try {
      await context.read<FirestoreService>().saveRoom(
            Room(
              id: existing?.id ?? '',
              roomId: roomId.text.trim(),
              roomName: roomName.text.trim(),
              department: dept.text.trim(),
              floor: int.tryParse(floor.text.trim()) ?? 0,
              unityNodeId: node.text.trim(),
            ),
          );
    } catch (e) {
      if (context.mounted) showAppSnackBar(context, e.toString(), isError: true);
    }
  }
}
