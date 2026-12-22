import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/offline_banner.dart';
import '../../models/qr_checkpoint.dart';
import '../../services/firestore_service.dart';

class CheckpointsCrudScreen extends StatelessWidget {
  const CheckpointsCrudScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    return Scaffold(
      appBar: AppBar(title: const Text('QR Checkpoints')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context, null),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: StreamBuilder(
              stream: firestore.watchCheckpoints(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Failed to load checkpoints: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data!;
                if (items.isEmpty) {
                  return const Center(child: Text('No checkpoints yet.'));
                }
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    return ListTile(
                      title: Text(item.checkpointName),
                      subtitle: Text('${item.qrPayload}\n${item.unityNodeId}'),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          try {
                            await firestore.deleteCheckpoint(item.id);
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

  Future<void> _edit(BuildContext context, QrCheckpoint? existing) async {
    final payload = TextEditingController(text: existing?.qrPayload ?? 'CAMPUS:LOC:');
    final name = TextEditingController(text: existing?.checkpointName);
    final node = TextEditingController(text: existing?.unityNodeId);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add checkpoint' : 'Edit checkpoint'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: payload, decoration: const InputDecoration(labelText: 'qr_payload')),
              TextField(controller: name, decoration: const InputDecoration(labelText: 'checkpoint_name')),
              TextField(controller: node, decoration: const InputDecoration(labelText: 'unity_node_id')),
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
      await context.read<FirestoreService>().saveCheckpoint(
            QrCheckpoint(
              id: existing?.id ?? '',
              qrPayload: payload.text.trim(),
              checkpointName: name.text.trim(),
              unityNodeId: node.text.trim(),
            ),
          );
    } catch (e) {
      if (context.mounted) showAppSnackBar(context, e.toString(), isError: true);
    }
  }
}
