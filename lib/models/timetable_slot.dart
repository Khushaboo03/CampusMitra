import 'package:cloud_firestore/cloud_firestore.dart';

class TimetableSlot {
  const TimetableSlot({
    required this.id,
    required this.roomId,
    required this.roomName,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.subject,
    required this.teacherName,
    this.isOccupied = true,
  });

  final String id;
  final String roomId;
  final String roomName;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String subject;
  final String teacherName;
  final bool isOccupied;

  factory TimetableSlot.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return TimetableSlot(
      id: doc.id,
      roomId: data['room_id'] as String? ?? '',
      roomName: data['room_name'] as String? ?? '',
      dayOfWeek: data['day_of_week'] as String? ?? 'Monday',
      startTime: data['start_time'] as String? ?? '09:00 AM',
      endTime: data['end_time'] as String? ?? '10:00 AM',
      subject: data['subject'] as String? ?? '',
      teacherName: data['teacher_name'] as String? ?? '',
      isOccupied: data['is_occupied'] as bool? ?? true,
    );
  }

  factory TimetableSlot.fromMap(String id, Map<String, dynamic> data) {
    return TimetableSlot(
      id: id,
      roomId: data['room_id'] as String? ?? '',
      roomName: data['room_name'] as String? ?? '',
      dayOfWeek: data['day_of_week'] as String? ?? 'Monday',
      startTime: data['start_time'] as String? ?? '09:00 AM',
      endTime: data['end_time'] as String? ?? '10:00 AM',
      subject: data['subject'] as String? ?? '',
      teacherName: data['teacher_name'] as String? ?? '',
      isOccupied: data['is_occupied'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'room_id': roomId,
        'room_name': roomName,
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'end_time': endTime,
        'subject': subject,
        'teacher_name': teacherName,
        'is_occupied': isOccupied,
      };
}
