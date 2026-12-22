import '../core/constants/app_constants.dart';
import '../models/chat_message.dart';
import 'firestore_service.dart';

class ChatbotIntentEngine {
  ChatbotIntentEngine(this._firestore);

  final FirestoreService _firestore;

  static final _whereIs = RegExp(
    r'where\s+(?:is|are)\s+(?:the\s+)?(.+?)[\?!.]*$',
    caseSensitive: false,
  );
  static final _titles = RegExp(
    r'^(prof\.?|professor|dr\.?|mr\.?|ms\.?|mrs\.?)\s+',
    caseSensitive: false,
  );

  Future<ChatMessage> reply(String rawQuery) async {
    final query = rawQuery.trim();
    final timestamp = DateTime.now();
    if (query.isEmpty) {
      return ChatMessage(
        id: timestamp.microsecondsSinceEpoch.toString(),
        author: ChatAuthor.bot,
        text: 'Please type a question, for example “Where is CS-101?” or “Is CS-101 available?”.',
        timestamp: timestamp,
      );
    }

    final lower = query.toLowerCase();

    // Friendly greeting handling
    if (lower == 'hi' || lower == 'hello' || lower == 'hey' || lower.contains('help')) {
      return ChatMessage(
        id: timestamp.microsecondsSinceEpoch.toString(),
        author: ChatAuthor.bot,
        text:
            'Hello! I am your Smart Campus Assistant. You can ask me:\n• “Where is Dr. Ayesha Khan?”\n• “Where is CS-LAB-1?”\n• “Is CS-101 available?”\n• “Show timetable for CS-101”',
        timestamp: timestamp,
      );
    }

    // Classroom availability & timetable check (Objective 11)
    final availabilityHit = await _tryClassroomAvailability(query);
    if (availabilityHit != null) return availabilityHit;

    final extracted = _extractSubject(query);

    // Teacher location query (Objective 8 & 10)
    final teacherHit = await _tryTeacher(extracted);
    if (teacherHit != null) return teacherHit;

    // Room query (Objective 8 & 9)
    final roomHit = await _tryRoom(extracted);
    if (roomHit != null) return roomHit;

    return ChatMessage(
      id: timestamp.microsecondsSinceEpoch.toString(),
      author: ChatAuthor.bot,
      text:
          'I could not match that to a room, timetable, or staff member. Try asking “Where is CS-101?” or “Where is Dr. Khan?”.',
      timestamp: timestamp,
    );
  }

  String _extractSubject(String query) {
    final match = _whereIs.firstMatch(query);
    final subject = (match?.group(1) ?? query).trim();
    return subject.replaceAll(_titles, '').trim();
  }

  Future<ChatMessage?> _tryClassroomAvailability(String query) async {
    final lower = query.toLowerCase();
    final isAvailabilityQuery = lower.contains('available') ||
        lower.contains('availability') ||
        lower.contains('free') ||
        lower.contains('vacant') ||
        lower.contains('timetable') ||
        lower.contains('schedule') ||
        lower.contains('occupied');

    if (!isAvailabilityQuery) return null;

    final rooms = await _firestore.fetchRooms();
    for (final room in rooms) {
      if (lower.contains(room.roomId.toLowerCase()) ||
          lower.contains(room.roomName.toLowerCase())) {
        final avail = await _firestore.checkClassroomAvailability(room.roomId);
        final timestamp = DateTime.now();

        final statusHeader = avail.isAvailable
            ? '🟢 ${room.roomName} (${room.roomId}) is currently AVAILABLE.'
            : '🔴 ${room.roomName} (${room.roomId}) is currently OCCUPIED.';

        return ChatMessage(
          id: timestamp.microsecondsSinceEpoch.toString(),
          author: ChatAuthor.bot,
          text: '$statusHeader\n${avail.statusSummary}',
          timestamp: timestamp,
          navigateAction: ChatNavigateAction(
            label: 'Navigate to ${room.roomName}',
            destNodeId: room.unityNodeId,
            destinationLabel: room.roomName,
          ),
        );
      }
    }
    return null;
  }

  Future<ChatMessage?> _tryTeacher(String subject) async {
    final teacher = await _firestore.findTeacherByName(subject);
    if (teacher == null) return null;
    final timestamp = DateTime.now();
    if (!teacher.isLocationVisible) {
      return ChatMessage(
        id: timestamp.microsecondsSinceEpoch.toString(),
        author: ChatAuthor.bot,
        text: 'Location currently unavailable (Teacher privacy mode active).',
        timestamp: timestamp,
      );
    }
    final room = teacher.currentRoomId.isEmpty
        ? null
        : await _firestore.fetchRoomByRoomId(teacher.currentRoomId);
    if (room == null) {
      return ChatMessage(
        id: timestamp.microsecondsSinceEpoch.toString(),
        author: ChatAuthor.bot,
        text:
            '${teacher.name} is ${AppConstants.statusInCollege}, but no room is assigned yet.',
        timestamp: timestamp,
      );
    }
    return ChatMessage(
      id: timestamp.microsecondsSinceEpoch.toString(),
      author: ChatAuthor.bot,
      text:
          '${teacher.name} is currently in ${room.roomName} (${room.roomId}), Floor ${room.floor}, ${room.department}.',
      timestamp: timestamp,
      navigateAction: ChatNavigateAction(
        label: 'Navigate to ${teacher.name}',
        destNodeId: room.unityNodeId,
        destinationLabel: teacher.name,
      ),
    );
  }

  Future<ChatMessage?> _tryRoom(String subject) async {
    final room = await _firestore.findRoomByQuery(subject);
    if (room == null) return null;
    final timestamp = DateTime.now();
    return ChatMessage(
      id: timestamp.microsecondsSinceEpoch.toString(),
      author: ChatAuthor.bot,
      text:
          '${room.roomName} (${room.roomId}) is on Floor ${room.floor} in ${room.department}.',
      timestamp: timestamp,
      navigateAction: ChatNavigateAction(
        label: 'Navigate to ${room.roomName}',
        destNodeId: room.unityNodeId,
        destinationLabel: room.roomName,
      ),
    );
  }
}
