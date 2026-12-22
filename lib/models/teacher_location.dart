import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';

class TeacherLocation {
  const TeacherLocation({
    required this.id,
    required this.teacherId,
    required this.name,
    required this.department,
    required this.currentRoomId,
    required this.status,
    this.lastUpdated,
    this.locationSharingEnabled = true,
    this.currentRoomName = '',
  });

  final String id;
  final String teacherId;
  final String name;
  final String department;
  final String currentRoomId;
  final String currentRoomName;
  final String status;
  final DateTime? lastUpdated;
  /// Teacher-controlled privacy: false means they have explicitly denied sharing.
  final bool locationSharingEnabled;

  /// True only when the teacher is in college AND has enabled sharing AND has checked into a room.
  bool get isLocationVisible =>
      status == AppConstants.statusInCollege &&
      locationSharingEnabled &&
      status != AppConstants.statusHidden;

  /// True when teacher is on campus (regardless of sharing preference).
  bool get isInCampus => status == AppConstants.statusInCollege;

  /// True when teacher is available and sharing (can be found by students).
  bool get isAvailableAndSharing => isLocationVisible && currentRoomId.isNotEmpty;

  factory TeacherLocation.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return TeacherLocation(
      id: doc.id,
      teacherId: data['teacher_id'] as String? ?? doc.id,
      name: data['name'] as String? ?? '',
      department: data['department'] as String? ?? '',
      currentRoomId: data['current_room_id'] as String? ?? '',
      currentRoomName: data['current_room_name'] as String? ?? '',
      status: data['status'] as String? ?? AppConstants.statusNotInCollege,
      lastUpdated: (data['last_updated'] as Timestamp?)?.toDate(),
      locationSharingEnabled: data['location_sharing_enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'teacher_id': teacherId,
        'name': name,
        'department': department,
        'current_room_id': currentRoomId,
        'current_room_name': currentRoomName,
        'status': status,
        'location_sharing_enabled': locationSharingEnabled,
        'last_updated': lastUpdated != null
            ? Timestamp.fromDate(lastUpdated!)
            : FieldValue.serverTimestamp(),
      };

  TeacherLocation copyWith({
    String? id,
    String? teacherId,
    String? name,
    String? department,
    String? currentRoomId,
    String? currentRoomName,
    String? status,
    DateTime? lastUpdated,
    bool? locationSharingEnabled,
  }) {
    return TeacherLocation(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      name: name ?? this.name,
      department: department ?? this.department,
      currentRoomId: currentRoomId ?? this.currentRoomId,
      currentRoomName: currentRoomName ?? this.currentRoomName,
      status: status ?? this.status,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      locationSharingEnabled: locationSharingEnabled ?? this.locationSharingEnabled,
    );
  }
}
