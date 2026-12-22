import 'package:cloud_firestore/cloud_firestore.dart';

class Room {
  const Room({
    required this.id,
    required this.roomId,
    required this.roomName,
    required this.department,
    required this.floor,
    required this.unityNodeId,
  });

  final String id;
  final String roomId;
  final String roomName;
  final String department;
  final int floor;
  final String unityNodeId;

  factory Room.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Room(
      id: doc.id,
      roomId: data['room_id'] as String? ?? '',
      roomName: data['room_name'] as String? ?? '',
      department: data['department'] as String? ?? '',
      floor: (data['floor'] as num?)?.toInt() ?? 0,
      unityNodeId: data['unity_node_id'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'room_id': roomId,
        'room_name': roomName,
        'department': department,
        'floor': floor,
        'unity_node_id': unityNodeId,
      };
}
