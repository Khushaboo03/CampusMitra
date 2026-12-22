import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/offline_banner.dart';
import '../../models/teacher_location.dart';
import '../../services/firestore_service.dart';

class StaffCrudScreen extends StatelessWidget {
  const StaffCrudScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Staff profiles')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context, null),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: StreamBuilder(
              stream: firestore.watchTeachers(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Failed to load staff: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data!;
                if (items.isEmpty) {
                  return const Center(child: Text('No staff profiles yet.'));
                }
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    return ListTile(
                      title: Text(item.name),
                      subtitle: Text(
                        '${item.department} · ${item.status} · ${item.currentRoomId}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          try {
                            await firestore.deleteTeacher(item.id);
                          } catch (e) {
                            if (context.mounted) {
                              showAppSnackBar(context, e.toString(), isError: true);
                            }
                          }
                        },
                      ),
                      onTap: () => _edit(context, item),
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

  Future<void> _edit(BuildContext context, TeacherLocation? existing) async {
    final teacherId = TextEditingController(text: existing?.teacherId);
    final name = TextEditingController(text: existing?.name);
    final dept = TextEditingController(text: existing?.department);
    final room = TextEditingController(text: existing?.currentRoomId);
    var status = existing?.status ?? AppConstants.statusNotInCollege;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(existing == null ? 'Add staff' : 'Edit staff'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: teacherId,
                  enabled: existing == null,
                  decoration: const InputDecoration(labelText: 'teacher_id'),
                ),
                TextField(controller: name, decoration: const InputDecoration(labelText: 'name')),
                TextField(
                  controller: dept,
                  decoration: const InputDecoration(labelText: 'department'),
                ),
                TextField(
                  controller: room,
                  decoration: const InputDecoration(labelText: 'current_room_id'),
                ),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'status'),
                  items: AppConstants.teacherStatuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setState(() => status = v ?? status),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (saved != true || !context.mounted) return;
    try {
      await context.read<FirestoreService>().saveTeacher(
            TeacherLocation(
              id: existing?.id ?? teacherId.text.trim(),
              teacherId: teacherId.text.trim(),
              name: name.text.trim(),
              department: dept.text.trim(),
              currentRoomId: room.text.trim(),
              status: status,
            ),
          );
    } catch (e) {
      if (context.mounted) showAppSnackBar(context, e.toString(), isError: true);
    }
  }
}
