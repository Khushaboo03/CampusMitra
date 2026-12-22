import 'package:cloud_firestore/cloud_firestore.dart';

class QrCheckpoint {
  const QrCheckpoint({
    required this.id,
    required this.qrPayload,
    required this.checkpointName,
    required this.unityNodeId,
  });

  final String id;
  final String qrPayload;
  final String checkpointName;
  final String unityNodeId;

  factory QrCheckpoint.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return QrCheckpoint(
      id: doc.id,
      qrPayload: data['qr_payload'] as String? ?? '',
      checkpointName: data['checkpoint_name'] as String? ?? '',
      unityNodeId: data['unity_node_id'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'qr_payload': qrPayload,
        'checkpoint_name': checkpointName,
        'unity_node_id': unityNodeId,
      };
}
