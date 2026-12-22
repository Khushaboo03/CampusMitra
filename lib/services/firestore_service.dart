import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user.dart';
import '../models/qr_checkpoint.dart';
import '../models/room.dart';
import '../models/teacher_location.dart';
import '../models/timetable_slot.dart';

class ClassroomAvailability {
  const ClassroomAvailability({
    required this.roomId,
    required this.roomName,
    required this.isAvailable,
    required this.statusSummary,
    this.currentLecture,
    this.nextLectureTime,
    required this.daySchedule,
  });

  final String roomId;
  final String roomName;
  final bool isAvailable;
  final String statusSummary;
  final String? currentLecture;
  final String? nextLectureTime;
  final List<TimetableSlot> daySchedule;
}

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore, bool isLive = true})
      : _db = _resolveFirestore(firestore, isLive) {
    _initMockStoreIfNeeded();
  }

  static FirebaseFirestore? _resolveFirestore(
    FirebaseFirestore? custom,
    bool isLive,
  ) {
    if (custom != null) return custom;
    if (!isLive) return null;
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseFirestore.instance;
      }
    } catch (e) {
      debugPrint('FirestoreService fallback to in-memory: $e');
    }
    return null;
  }

  final FirebaseFirestore? _db;
  bool get isLive => _db != null;

  // In-memory fallback state for virtual device / offline demo
  final List<Room> _mockRooms = [];
  final List<TeacherLocation> _mockTeachers = [];
  final List<QrCheckpoint> _mockCheckpoints = [];
  final List<TimetableSlot> _mockTimetable = [];
  final Map<String, AppUser> _mockUsers = {};

  final StreamController<List<Room>> _roomsCtrl =
      StreamController<List<Room>>.broadcast();
  final StreamController<List<TeacherLocation>> _teachersCtrl =
      StreamController<List<TeacherLocation>>.broadcast();
  final StreamController<List<QrCheckpoint>> _checkpointsCtrl =
      StreamController<List<QrCheckpoint>>.broadcast();
  final StreamController<List<TimetableSlot>> _timetableCtrl =
      StreamController<List<TimetableSlot>>.broadcast();
  final Map<String, StreamController<TeacherLocation?>> _teacherSingleCtrls = {};
  final Map<String, StreamController<AppUser?>> _userCtrls = {};

  void _initMockStoreIfNeeded() {
    _mockRooms.addAll([
      // ══════════════════════════════════════════════════════════════
      // GROUND FLOOR (floor: 0)
      // Routes: Main_Entrance → GF_Corridor_01 → …
      // ══════════════════════════════════════════════════════════════
      const Room(
        id: 'EL-101',
        roomId: 'EL-101',
        roomName: 'Power Electronics & Drives Lab',
        department: 'Electrical Engineering',
        floor: 0,
        unityNodeId: 'N_EL_101',
      ),
      const Room(
        id: 'EL-102',
        roomId: 'EL-102',
        roomName: 'Electrical Measurement & Control Lab',
        department: 'Electrical Engineering',
        floor: 0,
        unityNodeId: 'N_EL_102',
      ),
      const Room(
        id: 'EL-103',
        roomId: 'EL-103',
        roomName: 'Switchgear & Protection Lab',
        department: 'Electrical Engineering',
        floor: 0,
        unityNodeId: 'N_EL_103',
      ),
      const Room(
        id: 'EL-104',
        roomId: 'EL-104',
        roomName: 'Analog & Digital Circuit Lab',
        department: 'Electrical Engineering',
        floor: 0,
        unityNodeId: 'N_EL_104',
      ),
      const Room(
        id: 'GF-GEN-T',
        roomId: 'GF-GEN-T',
        roomName: "Gen's Toilet - Ground Floor",
        department: 'Common',
        floor: 0,
        unityNodeId: 'N_EL_105',  // mapped to nearest existing node
      ),
      const Room(
        id: 'GF-LADIES-T',
        roomId: 'GF-LADIES-T',
        roomName: "Ladies Toilet - Ground Floor",
        department: 'Common',
        floor: 0,
        unityNodeId: 'N_EL_106',  // mapped to nearest existing node
      ),
      const Room(
        id: 'EL-106',
        roomId: 'EL-106',
        roomName: 'Girls Common Room',
        department: 'Common',
        floor: 0,
        unityNodeId: 'N_EL_106',
      ),
      const Room(
        id: 'EL-107',
        roomId: 'EL-107',
        roomName: 'PG Classroom',
        department: 'Electronics & Telecommunication',
        floor: 0,
        unityNodeId: 'N_ENT_107',
      ),
      const Room(
        id: 'EL-108',
        roomId: 'EL-108',
        roomName: 'Computational Lab',
        department: 'Electrical Engineering',
        floor: 0,
        unityNodeId: 'N_EL_108',
      ),
      const Room(
        id: 'GF-FACULTY',
        roomId: 'GF-FACULTY',
        roomName: 'Ground Floor Faculty Room',
        department: 'Electrical Engineering',
        floor: 0,
        unityNodeId: 'N_FAC_GF',
      ),
      const Room(
        id: 'EL-110',
        roomId: 'EL-110',
        roomName: 'Electrical Machines - I Lab',
        department: 'Electrical Engineering',
        floor: 0,
        unityNodeId: 'N_EL_110',
      ),
      const Room(
        id: 'EL-111',
        roomId: 'EL-111',
        roomName: 'Electrical Machines - II Lab',
        department: 'Electrical Engineering',
        floor: 0,
        unityNodeId: 'N_EL_111',
      ),

      // ══════════════════════════════════════════════════════════════
      // FIRST FLOOR (floor: 1)
      // Routes via GF_STAIR_B (B-side) and GF_STAIR_A (A-side)
      // ══════════════════════════════════════════════════════════════
      const Room(
        id: 'AI-201',
        roomId: 'AI-201',
        roomName: 'Machine Learning Lab',
        department: 'AI & Data Science',
        floor: 1,
        unityNodeId: 'N_AI_201',
      ),
      const Room(
        id: 'AI-202',
        roomId: 'AI-202',
        roomName: 'Deep Learning Lab',
        department: 'AI & Data Science',
        floor: 1,
        unityNodeId: 'N_AI_202',
      ),
      const Room(
        id: 'CSE-203',
        roomId: 'CSE-203',
        roomName: 'Classroom 8',
        department: 'Computer Engineering',
        floor: 1,
        unityNodeId: 'N_CSE_203',
      ),
      const Room(
        id: 'CSE-204',
        roomId: 'CSE-204',
        roomName: 'CSE-204 / AI-204-A Classroom',
        department: 'Computer & AI',
        floor: 1,
        unityNodeId: 'N_CSE_203',  // shares nearest node
      ),
      const Room(
        id: 'FF-GEN-T',
        roomId: 'FF-GEN-T',
        roomName: "Gen's Toilet - First Floor",
        department: 'Common',
        floor: 1,
        unityNodeId: 'N_ENT_205',  // mapped to nearest existing node
      ),
      const Room(
        id: 'FF-LADIES-T',
        roomId: 'FF-LADIES-T',
        roomName: "Ladies Toilet - First Floor",
        department: 'Common',
        floor: 1,
        unityNodeId: 'N_ENT_205',  // mapped to nearest existing node
      ),
      const Room(
        id: 'ENT-205',
        roomId: 'ENT-205',
        roomName: 'Classroom - 2',
        department: 'Electronics & Telecommunication',
        floor: 1,
        unityNodeId: 'N_ENT_205',
      ),
      const Room(
        id: 'EL-206',
        roomId: 'EL-206',
        roomName: 'Classroom - 6',
        department: 'Electrical Engineering',
        floor: 1,
        unityNodeId: 'N_EL_206',
      ),
      const Room(
        id: 'EL-207',
        roomId: 'EL-207',
        roomName: 'HOD Electrical Engg',
        department: 'Electrical Engineering',
        floor: 1,
        unityNodeId: 'N_EL_207',
      ),
      const Room(
        id: 'CR-208',
        roomId: 'CR-208',
        roomName: 'Classroom - 7',
        department: 'Common',
        floor: 1,
        unityNodeId: 'N_CR_208',
      ),
      const Room(
        id: 'AI-209',
        roomId: 'AI-209',
        roomName: 'Artificial Intelligence Lab',
        department: 'AI & Data Science',
        floor: 1,
        unityNodeId: 'N_AI_209',
      ),
      const Room(
        id: 'AI-210',
        roomId: 'AI-210',
        roomName: 'Data Science Lab',
        department: 'AI & Data Science',
        floor: 1,
        unityNodeId: 'N_AI_210',
      ),

      // ══════════════════════════════════════════════════════════════
      // SECOND FLOOR (floor: 2)
      // Routes via SF_STAIR_B (B-side) and SF_STAIR_A (A-side)
      // ══════════════════════════════════════════════════════════════
      const Room(
        id: 'SF-FACULTY',
        roomId: 'SF-FACULTY',
        roomName: 'Second Floor Faculty Room',
        department: 'Computer & AI',
        floor: 2,
        unityNodeId: 'N_AI_303',
      ),
      const Room(
        id: 'AI-311',
        roomId: 'AI-311',
        roomName: 'Classroom - 3',
        department: 'AI & Data Science',
        floor: 2,
        unityNodeId: 'N_AI_311',
      ),
      const Room(
        id: 'AI-301',
        roomId: 'AI-301',
        roomName: 'Project Lab',
        department: 'AI & Data Science',
        floor: 2,
        unityNodeId: 'N_AI_301',
      ),
      const Room(
        id: 'CSE-302',
        roomId: 'CSE-302',
        roomName: 'CSE-302 (C) Classroom - 5',
        department: 'Computer Engineering',
        floor: 2,
        unityNodeId: 'N_CSE_302',
      ),
      const Room(
        id: 'CSE-304',
        roomId: 'CSE-304',
        roomName: 'CSE-304 (C) Classroom - 6',
        department: 'Computer Engineering',
        floor: 2,
        unityNodeId: 'N_CSE_304',
      ),
      const Room(
        id: 'CSE-305',
        roomId: 'CSE-305',
        roomName: 'Classroom - 7',
        department: 'Computer Engineering',
        floor: 2,
        unityNodeId: 'N_CSE_305',
      ),
      const Room(
        id: 'SF-GEN-T',
        roomId: 'SF-GEN-T',
        roomName: "Gen's Toilet - Second Floor",
        department: 'Common',
        floor: 2,
        unityNodeId: 'N_CSE_305',  // mapped to nearest existing node
      ),
      const Room(
        id: 'SF-LADIES-T',
        roomId: 'SF-LADIES-T',
        roomName: "Ladies Toilet - Second Floor",
        department: 'Common',
        floor: 2,
        unityNodeId: 'N_CSE_305',  // mapped to nearest existing node
      ),
      const Room(
        id: 'AI-308',
        roomId: 'AI-308',
        roomName: 'HOD Cabin',
        department: 'AI & Data Science',
        floor: 2,
        unityNodeId: 'N_AI_308',
      ),
      const Room(
        id: 'AI-307',
        roomId: 'AI-307',
        roomName: 'Classroom - 1',
        department: 'AI & Data Science',
        floor: 2,
        unityNodeId: 'N_AI_307',
      ),
      const Room(
        id: 'CSE-AI-306',
        roomId: 'CSE-AI-306',
        roomName: 'CSE & AI - 306/306A Internet of Things Lab',
        department: 'Computer & AI',
        floor: 2,
        unityNodeId: 'N_CSE_AI_306',
      ),
      const Room(
        id: 'AI-309',
        roomId: 'AI-309',
        roomName: 'AI-309 Classroom - 2',
        department: 'AI & Data Science',
        floor: 2,
        unityNodeId: 'N_AL_309',
      ),
      const Room(
        id: 'AI-310',
        roomId: 'AI-310',
        roomName: 'Programming Lab',
        department: 'AI & Data Science',
        floor: 2,
        unityNodeId: 'N_AI_310',
      ),
      const Room(
        id: 'DEPT-OFFICE',
        roomId: 'DEPT-OFFICE',
        roomName: 'Department Office',
        department: 'Computer & AI',
        floor: 2,
        unityNodeId: 'N_DEPT_OFFICE',
      ),

      // ── Compatibility / legacy entries (kept for QR & chatbot) ──
      const Room(
        id: 'CS-LAB-1',
        roomId: 'CS-LAB-1',
        roomName: 'Computer Lab 1',
        department: 'Computer Engineering',
        floor: 1,
        unityNodeId: 'N_EL_108',
      ),
      const Room(
        id: 'CS-101',
        roomId: 'CS-101',
        roomName: 'CS Classroom 101',
        department: 'Computer Engineering',
        floor: 1,
        unityNodeId: 'N_CSE_203',
      ),
    ]);

    _mockTeachers.addAll([
      TeacherLocation(
        id: 'hod-electrical',
        teacherId: 'hod-electrical',
        name: 'Dr. V. K. Sharma (HOD Electrical)',
        department: 'Electrical Engineering',
        currentRoomId: 'EL-207',
        currentRoomName: 'HOD Electrical Engg',
        status: AppConstants.statusInCollege,
        locationSharingEnabled: true,
        lastUpdated: DateTime.now(),
      ),
      TeacherLocation(
        id: 'hod-ai',
        teacherId: 'hod-ai',
        name: 'Dr. M. S. Otari (HOD AI & DS)',
        department: 'AI & Data Science',
        currentRoomId: 'AI-308',
        currentRoomName: 'HOD Cabin',
        status: AppConstants.statusInCollege,
        locationSharingEnabled: true,
        lastUpdated: DateTime.now(),
      ),
      TeacherLocation(
        id: 'teacher-nlp-adhatrao',
        teacherId: 'teacher-nlp-adhatrao',
        name: 'Prof. A. S. Adhatrao',
        department: 'AI & Data Science',
        currentRoomId: 'AI-201',
        currentRoomName: 'Machine Learning Lab',
        status: AppConstants.statusInCollege,
        locationSharingEnabled: true,
        lastUpdated: DateTime.now(),
      ),
      TeacherLocation(
        id: 'teacher-acv-chanderki',
        teacherId: 'teacher-acv-chanderki',
        name: 'Prof. G. N. Chanderki',
        department: 'AI & Data Science',
        currentRoomId: 'AI-209',
        currentRoomName: 'Artificial Intelligence Lab',
        status: AppConstants.statusInCollege,
        locationSharingEnabled: true,
        lastUpdated: DateTime.now(),
      ),
      TeacherLocation(
        id: 'teacher-de-sangolgi',
        teacherId: 'teacher-de-sangolgi',
        name: 'Prof. V. A. Sangolgi',
        department: 'AI & Data Science',
        currentRoomId: 'AI-301',
        currentRoomName: 'Project Lab',
        status: AppConstants.statusInCollege,
        locationSharingEnabled: true,
        lastUpdated: DateTime.now(),
      ),
      TeacherLocation(
        id: 'teacher-fsd-swami',
        teacherId: 'teacher-fsd-swami',
        name: 'Prof. G. N. Swami',
        department: 'AI & Data Science',
        currentRoomId: 'AI-202',
        currentRoomName: 'Deep Learning Lab',
        status: AppConstants.statusInCollege,
        locationSharingEnabled: true,
        lastUpdated: DateTime.now(),
      ),
      TeacherLocation(
        id: 'teacher-bct-sanmukh',
        teacherId: 'teacher-bct-sanmukh',
        name: 'Prof. S. G. Sanmukh',
        department: 'AI & Data Science',
        currentRoomId: 'AI-210',
        currentRoomName: 'Data Science Lab',
        status: AppConstants.statusInCollege,
        locationSharingEnabled: true,
        lastUpdated: DateTime.now(),
      ),
      TeacherLocation(
        id: 'teacher-ipr-aherwadi',
        teacherId: 'teacher-ipr-aherwadi',
        name: 'Prof. N. B. Aherwadi',
        department: 'AI & Data Science',
        currentRoomId: 'AI-310',
        currentRoomName: 'Programming Lab',
        status: AppConstants.statusInCollege,
        locationSharingEnabled: true,
        lastUpdated: DateTime.now(),
      ),
      TeacherLocation(
        id: 'teacher-ayesha-khan',
        teacherId: 'teacher-ayesha-khan',
        name: 'Prof. Langote',
        department: 'Computer Science Engineering',
        currentRoomId: 'CSE-201',
        currentRoomName: 'Network Lab',
        status: AppConstants.statusInCollege,
        locationSharingEnabled: true,
        lastUpdated: DateTime.now(),
      ),
      TeacherLocation(
        id: 'prof-sharma-demo',
        teacherId: 'prof-sharma-demo',
        name: 'Prof. Sharma',
        department: 'Computer Engineering',
        currentRoomId: 'CSE-203',
        currentRoomName: 'Classroom 8',
        status: AppConstants.statusInCollege,
        locationSharingEnabled: true,
        lastUpdated: DateTime.now(),
      ),
      TeacherLocation(
        id: 'teacher-patel-demo',
        teacherId: 'teacher-patel-demo',
        name: 'Dr. Ramesh Patel',
        department: 'Computer Engineering',
        currentRoomId: 'AI-303',
        currentRoomName: 'Faculty Room',
        status: AppConstants.statusInCollege,
        locationSharingEnabled: false,  // Privacy: sharing denied
        lastUpdated: DateTime.now(),
      ),
      TeacherLocation(
        id: 'teacher-on-leave',
        teacherId: 'teacher-on-leave',
        name: 'Prof. Anita Desai',
        department: 'Electrical Engineering',
        currentRoomId: '',
        currentRoomName: '',
        status: AppConstants.statusOnLeave,
        locationSharingEnabled: true,
        lastUpdated: DateTime.now(),
      ),
    ]);

    _mockCheckpoints.addAll([
      const QrCheckpoint(
        id: 'chk-cs-entrance',
        qrPayload: 'CAMPUS:LOC:CS-ENTRANCE',
        checkpointName: 'CS Main Entrance',
        unityNodeId: 'N003',
      ),
      const QrCheckpoint(
        id: 'chk-cs-101',
        qrPayload: 'CAMPUS:LOC:CS-101',
        checkpointName: 'Classroom 101 Lobby',
        unityNodeId: 'N014',
      ),
      const QrCheckpoint(
        id: 'chk-cs-lab1',
        qrPayload: 'CAMPUS:LOC:CS-LAB-1',
        checkpointName: 'Computer Lab 1 Gate',
        unityNodeId: 'N013',
      ),
      const QrCheckpoint(
        id: 'chk-library',
        qrPayload: 'CAMPUS:LOC:LIB-G01',
        checkpointName: 'Campus Library Entrance',
        unityNodeId: 'N030',
      ),
    ]);

    _mockTimetable.addAll([
      const TimetableSlot(
        id: 'tt-1',
        roomId: 'CS-101',
        roomName: 'CS Classroom 101',
        dayOfWeek: 'Monday',
        startTime: '09:00 AM',
        endTime: '10:00 AM',
        subject: 'Data Structures & Algorithms',
        teacherName: 'Prof. Sharma',
        isOccupied: true,
      ),
      const TimetableSlot(
        id: 'tt-2',
        roomId: 'CS-101',
        roomName: 'CS Classroom 101',
        dayOfWeek: 'Monday',
        startTime: '10:00 AM',
        endTime: '11:00 AM',
        subject: 'Theory of Computation',
        teacherName: 'Dr. Ayesha Khan',
        isOccupied: true,
      ),
      const TimetableSlot(
        id: 'tt-3',
        roomId: 'CS-101',
        roomName: 'CS Classroom 101',
        dayOfWeek: 'Monday',
        startTime: '11:00 AM',
        endTime: '12:00 PM',
        subject: 'Classroom Free / Study Hour',
        teacherName: 'None',
        isOccupied: false,
      ),
      const TimetableSlot(
        id: 'tt-4',
        roomId: 'CS-LAB-1',
        roomName: 'Computer Lab 1',
        dayOfWeek: 'Monday',
        startTime: '09:00 AM',
        endTime: '11:00 AM',
        subject: 'Operating Systems Practical',
        teacherName: 'Dr. Ayesha Khan',
        isOccupied: true,
      ),
      const TimetableSlot(
        id: 'tt-5',
        roomId: 'CS-LAB-1',
        roomName: 'Computer Lab 1',
        dayOfWeek: 'Monday',
        startTime: '11:00 AM',
        endTime: '01:00 PM',
        subject: 'Open Lab / Project Practice',
        teacherName: 'Lab Assistant',
        isOccupied: false,
      ),
      const TimetableSlot(
        id: 'tt-6',
        roomId: 'CS-102',
        roomName: 'CS Lecture Hall 102',
        dayOfWeek: 'Monday',
        startTime: '09:00 AM',
        endTime: '10:30 AM',
        subject: 'Artificial Intelligence & ML',
        teacherName: 'Dr. Ramesh Patel',
        isOccupied: true,
      ),
    ]);

    _mockUsers['student-demo'] = const AppUser(
      uid: 'student-demo',
      email: 'student@campus.edu',
      displayName: 'Alex Johnson (Student)',
      role: AppConstants.roleStudent,
      department: 'Computer Engineering',
    );

    _mockUsers['teacher-ayesha-khan'] = const AppUser(
      uid: 'teacher-ayesha-khan',
      email: 'ayesha@campus.edu',
      displayName: 'Dr. Ayesha Khan',
      role: AppConstants.roleTeacher,
      department: 'Computer Engineering',
    );

    _mockUsers['admin-demo'] = const AppUser(
      uid: 'admin-demo',
      email: 'admin@campus.edu',
      displayName: 'System Admin',
      role: AppConstants.roleAdmin,
      department: 'Campus Administration',
    );
  }

  CollectionReference<Map<String, dynamic>>? get _users =>
      _db?.collection(AppConstants.usersCollection);
  CollectionReference<Map<String, dynamic>>? get _rooms =>
      _db?.collection(AppConstants.roomsCollection);
  CollectionReference<Map<String, dynamic>>? get _teachers =>
      _db?.collection(AppConstants.teacherLocationsCollection);
  CollectionReference<Map<String, dynamic>>? get _checkpoints =>
      _db?.collection(AppConstants.qrCheckpointsCollection);
  CollectionReference<Map<String, dynamic>>? get _timetable =>
      _db?.collection(AppConstants.timetableCollection);

  // Users
  Future<void> upsertUser(AppUser user) async {
    _mockUsers[user.uid] = user;
    _userCtrls[user.uid]?.add(user);
    if (_users != null) {
      await _users!.doc(user.uid).set(user.toMap(), SetOptions(merge: true));
    }
  }

  Future<void> updateUserProfile({
    required String uid,
    required String displayName,
    required String department,
  }) async {
    final existing = await fetchUser(uid);
    if (existing != null) {
      final updated = existing.copyWith(
        displayName: displayName,
        department: department,
      );
      await upsertUser(updated);
      if (existing.isTeacher) {
        final teacher = await fetchTeacher(uid);
        if (teacher != null) {
          await saveTeacher(TeacherLocation(
            id: teacher.id,
            teacherId: teacher.teacherId,
            name: displayName,
            department: department,
            currentRoomId: teacher.currentRoomId,
            status: teacher.status,
            lastUpdated: DateTime.now(),
          ));
        }
      }
    }
  }

  Future<AppUser?> fetchUser(String uid) async {
    if (_users != null) {
      try {
        final snap = await _users!.doc(uid).get();
        if (snap.exists) return AppUser.fromDoc(snap);
      } catch (e) {
        debugPrint('fetchUser live failed, falling back to mock: $e');
      }
    }
    return _mockUsers[uid];
  }

  Stream<AppUser?> watchUser(String uid) {
    if (_users != null) {
      try {
        return _users!.doc(uid).snapshots().map((snap) {
          if (!snap.exists) return _mockUsers[uid];
          return AppUser.fromDoc(snap);
        });
      } catch (e) {
        debugPrint('watchUser live stream failed: $e');
      }
    }
    final ctrl = _userCtrls.putIfAbsent(
      uid,
      () => StreamController<AppUser?>.broadcast(
        onListen: () => _userCtrls[uid]?.add(_mockUsers[uid]),
      ),
    );
    Future.microtask(() => ctrl.add(_mockUsers[uid]));
    return ctrl.stream;
  }

  // Rooms
  Stream<List<Room>> watchRooms() {
    if (_rooms != null) {
      try {
        return _rooms!.snapshots().map((s) {
          final rooms = s.docs.map(Room.fromDoc).toList()
            ..sort((a, b) => a.roomId.compareTo(b.roomId));
          return rooms.isNotEmpty ? rooms : List<Room>.from(_mockRooms);
        });
      } catch (e) {
        debugPrint('watchRooms live stream failed: $e');
      }
    }
    Future.microtask(() => _roomsCtrl.add(List<Room>.from(_mockRooms)));
    return _roomsCtrl.stream;
  }

  Future<List<Room>> fetchRooms() async {
    if (_rooms != null) {
      try {
        final snap = await _rooms!.get();
        final list = snap.docs.map(Room.fromDoc).toList();
        if (list.isNotEmpty) return list;
      } catch (e) {
        debugPrint('fetchRooms live failed: $e');
      }
    }
    return List<Room>.from(_mockRooms);
  }

  Future<Room?> fetchRoomByRoomId(String roomId) async {
    final list = await fetchRooms();
    for (final r in list) {
      if (r.roomId.toLowerCase() == roomId.toLowerCase()) return r;
    }
    return null;
  }

  Future<Room?> findRoomByQuery(String query) async {
    final rooms = await fetchRooms();
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return null;
    for (final room in rooms) {
      if (room.roomId.toLowerCase() == q || room.roomName.toLowerCase() == q) {
        return room;
      }
    }
    for (final room in rooms) {
      if (room.roomName.toLowerCase().contains(q) ||
          room.roomId.toLowerCase().contains(q)) {
        return room;
      }
    }
    return null;
  }

  Future<void> saveRoom(Room room) async {
    final index = _mockRooms.indexWhere((r) => r.roomId == room.roomId);
    if (index >= 0) {
      _mockRooms[index] = room;
    } else {
      _mockRooms.add(room);
    }
    _roomsCtrl.add(List<Room>.from(_mockRooms));

    if (_rooms != null) {
      final ref = room.id.isEmpty ? _rooms!.doc() : _rooms!.doc(room.id);
      await ref.set(room.toMap());
    }
  }

  Future<void> deleteRoom(String id) async {
    _mockRooms.removeWhere((r) => r.id == id || r.roomId == id);
    _roomsCtrl.add(List<Room>.from(_mockRooms));
    if (_rooms != null) {
      await _rooms!.doc(id).delete();
    }
  }

  // QR Checkpoints
  Stream<List<QrCheckpoint>> watchCheckpoints() {
    if (_checkpoints != null) {
      try {
        return _checkpoints!.snapshots().map((s) {
          final items = s.docs.map(QrCheckpoint.fromDoc).toList()
            ..sort((a, b) => a.checkpointName.compareTo(b.checkpointName));
          return items.isNotEmpty
              ? items
              : List<QrCheckpoint>.from(_mockCheckpoints);
        });
      } catch (e) {
        debugPrint('watchCheckpoints live stream failed: $e');
      }
    }
    Future.microtask(
        () => _checkpointsCtrl.add(List<QrCheckpoint>.from(_mockCheckpoints)));
    return _checkpointsCtrl.stream;
  }

  Future<QrCheckpoint?> fetchCheckpointByPayload(String payload) async {
    if (_checkpoints != null) {
      try {
        final snap = await _checkpoints!
            .where('qr_payload', isEqualTo: payload)
            .limit(1)
            .get();
        if (snap.docs.isNotEmpty) {
          return QrCheckpoint.fromDoc(snap.docs.first);
        }
      } catch (e) {
        debugPrint('fetchCheckpointByPayload live failed: $e');
      }
    }
    for (final chk in _mockCheckpoints) {
      if (chk.qrPayload.toLowerCase() == payload.toLowerCase()) return chk;
    }
    return null;
  }

  Future<void> saveCheckpoint(QrCheckpoint checkpoint) async {
    final index =
        _mockCheckpoints.indexWhere((c) => c.qrPayload == checkpoint.qrPayload);
    if (index >= 0) {
      _mockCheckpoints[index] = checkpoint;
    } else {
      _mockCheckpoints.add(checkpoint);
    }
    _checkpointsCtrl.add(List<QrCheckpoint>.from(_mockCheckpoints));

    if (_checkpoints != null) {
      final ref = checkpoint.id.isEmpty
          ? _checkpoints!.doc()
          : _checkpoints!.doc(checkpoint.id);
      await ref.set(checkpoint.toMap());
    }
  }

  Future<void> deleteCheckpoint(String id) async {
    _mockCheckpoints.removeWhere((c) => c.id == id);
    _checkpointsCtrl.add(List<QrCheckpoint>.from(_mockCheckpoints));
    if (_checkpoints != null) {
      await _checkpoints!.doc(id).delete();
    }
  }

  // Teachers
  Stream<List<TeacherLocation>> watchTeachers() {
    if (_teachers != null) {
      try {
        return _teachers!.snapshots().map((s) {
          final items = s.docs.map(TeacherLocation.fromDoc).toList()
            ..sort((a, b) => a.name.compareTo(b.name));
          return items.isNotEmpty
              ? items
              : List<TeacherLocation>.from(_mockTeachers);
        });
      } catch (e) {
        debugPrint('watchTeachers live stream failed: $e');
      }
    }
    Future.microtask(
        () => _teachersCtrl.add(List<TeacherLocation>.from(_mockTeachers)));
    return _teachersCtrl.stream;
  }

  Stream<TeacherLocation?> watchTeacher(String teacherId) {
    if (_teachers != null) {
      try {
        return _teachers!.doc(teacherId).snapshots().map((snap) {
          if (!snap.exists) {
            return _mockTeachers.cast<TeacherLocation?>().firstWhere(
                  (t) => t?.teacherId == teacherId || t?.id == teacherId,
                  orElse: () => null,
                );
          }
          return TeacherLocation.fromDoc(snap);
        });
      } catch (e) {
        debugPrint('watchTeacher live stream failed: $e');
      }
    }
    final ctrl = _teacherSingleCtrls.putIfAbsent(
      teacherId,
      () => StreamController<TeacherLocation?>.broadcast(),
    );
    final match = _mockTeachers.cast<TeacherLocation?>().firstWhere(
          (t) => t?.teacherId == teacherId || t?.id == teacherId,
          orElse: () => null,
        );
    Future.microtask(() => ctrl.add(match));
    return ctrl.stream;
  }

  Future<TeacherLocation?> fetchTeacher(String teacherId) async {
    if (_teachers != null) {
      try {
        final snap = await _teachers!.doc(teacherId).get();
        if (snap.exists) return TeacherLocation.fromDoc(snap);
      } catch (e) {
        debugPrint('fetchTeacher live failed: $e');
      }
    }
    return _mockTeachers.cast<TeacherLocation?>().firstWhere(
          (t) => t?.teacherId == teacherId || t?.id == teacherId,
          orElse: () => null,
        );
  }

  Future<TeacherLocation?> findTeacherByName(String query) async {
    List<TeacherLocation> teachers = [];
    if (_teachers != null) {
      try {
        final snap = await _teachers!.get();
        teachers = snap.docs.map(TeacherLocation.fromDoc).toList();
      } catch (e) {
        debugPrint('findTeacherByName live failed: $e');
      }
    }
    if (teachers.isEmpty) teachers = List.from(_mockTeachers);

    final q = query.trim().toLowerCase();
    if (q.isEmpty) return null;
    for (final teacher in teachers) {
      if (teacher.name.toLowerCase() == q) return teacher;
    }
    final matches =
        teachers.where((t) => t.name.toLowerCase().contains(q)).toList();
    if (matches.isEmpty) return null;
    matches.sort((a, b) => a.name.length.compareTo(b.name.length));
    return matches.first;
  }

  Future<void> createTeacherProfile({
    required String teacherId,
    required String name,
    required String department,
  }) async {
    final t = TeacherLocation(
      id: teacherId,
      teacherId: teacherId,
      name: name,
      department: department,
      currentRoomId: '',
      status: AppConstants.statusNotInCollege,
      lastUpdated: DateTime.now(),
    );
    await saveTeacher(t);
  }

  Future<void> saveTeacher(TeacherLocation teacher) async {
    final index =
        _mockTeachers.indexWhere((t) => t.teacherId == teacher.teacherId);
    if (index >= 0) {
      _mockTeachers[index] = teacher;
    } else {
      _mockTeachers.add(teacher);
    }
    _teachersCtrl.add(List<TeacherLocation>.from(_mockTeachers));
    _teacherSingleCtrls[teacher.teacherId]?.add(teacher);

    if (_teachers != null) {
      final ref = teacher.id.isEmpty
          ? _teachers!.doc(teacher.teacherId)
          : _teachers!.doc(teacher.id);
      await ref.set({
        ...teacher.toMap(),
        'last_updated': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> deleteTeacher(String id) async {
    _mockTeachers.removeWhere((t) => t.id == id || t.teacherId == id);
    _teachersCtrl.add(List<TeacherLocation>.from(_mockTeachers));
    if (_teachers != null) {
      await _teachers!.doc(id).delete();
    }
  }

  Future<void> updateTeacherStatus({
    required String teacherId,
    required String status,
    String? currentRoomId,
  }) async {
    final existing = await fetchTeacher(teacherId);
    final updated = TeacherLocation(
      id: existing?.id ?? teacherId,
      teacherId: teacherId,
      name: existing?.name ?? 'Teacher',
      department: existing?.department ?? '',
      currentRoomId: currentRoomId ?? existing?.currentRoomId ?? '',
      status: status,
      lastUpdated: DateTime.now(),
    );
    await saveTeacher(updated);
  }

  Future<void> updateTeacherRoom({
    required String teacherId,
    required String roomId,
    String? roomName,
  }) async {
    final existing = await fetchTeacher(teacherId);
    // If roomName is not provided, try to resolve it from rooms list
    String resolvedRoomName = roomName ?? '';
    if (resolvedRoomName.isEmpty && roomId.isNotEmpty) {
      final room = await fetchRoomByRoomId(roomId);
      resolvedRoomName = room?.roomName ?? roomId;
    }
    final updated = TeacherLocation(
      id: existing?.id ?? teacherId,
      teacherId: teacherId,
      name: existing?.name ?? 'Teacher',
      department: existing?.department ?? '',
      currentRoomId: roomId,
      currentRoomName: resolvedRoomName,
      status: AppConstants.statusInCollege,
      locationSharingEnabled: existing?.locationSharingEnabled ?? true,
      lastUpdated: DateTime.now(),
    );
    await saveTeacher(updated);
  }

  /// Toggle whether a teacher is sharing their location with others.
  Future<void> updateTeacherLocationSharing({
    required String teacherId,
    required bool sharingEnabled,
  }) async {
    final existing = await fetchTeacher(teacherId);
    if (existing == null) return;
    final updated = existing.copyWith(
      locationSharingEnabled: sharingEnabled,
      lastUpdated: DateTime.now(),
    );
    await saveTeacher(updated);
  }

  // Timetable & Classroom Availability (Objective 7 & 11)
  Stream<List<TimetableSlot>> watchTimetable({String? roomId}) {
    if (_timetable != null) {
      try {
        Query<Map<String, dynamic>> q = _timetable!;
        if (roomId != null && roomId.isNotEmpty) {
          q = q.where('room_id', isEqualTo: roomId);
        }
        return q.snapshots().map((s) {
          final items = s.docs.map(TimetableSlot.fromDoc).toList();
          return items.isNotEmpty
              ? items
              : _filterMockTimetable(roomId: roomId);
        });
      } catch (e) {
        debugPrint('watchTimetable live stream failed: $e');
      }
    }
    Future.microtask(() =>
        _timetableCtrl.add(_filterMockTimetable(roomId: roomId)));
    return _timetableCtrl.stream;
  }

  List<TimetableSlot> _filterMockTimetable({String? roomId}) {
    if (roomId == null || roomId.isEmpty) {
      return List<TimetableSlot>.from(_mockTimetable);
    }
    return _mockTimetable
        .where((t) => t.roomId.toLowerCase() == roomId.toLowerCase())
        .toList();
  }

  Future<List<TimetableSlot>> fetchTimetable({String? roomId}) async {
    if (_timetable != null) {
      try {
        Query<Map<String, dynamic>> q = _timetable!;
        if (roomId != null && roomId.isNotEmpty) {
          q = q.where('room_id', isEqualTo: roomId);
        }
        final snap = await q.get();
        final list = snap.docs.map(TimetableSlot.fromDoc).toList();
        if (list.isNotEmpty) return list;
      } catch (e) {
        debugPrint('fetchTimetable live failed: $e');
      }
    }
    return _filterMockTimetable(roomId: roomId);
  }

  Future<void> saveTimetableSlot(TimetableSlot slot) async {
    final index = _mockTimetable.indexWhere((t) => t.id == slot.id);
    if (index >= 0) {
      _mockTimetable[index] = slot;
    } else {
      _mockTimetable.add(slot);
    }
    _timetableCtrl.add(List<TimetableSlot>.from(_mockTimetable));

    if (_timetable != null) {
      final ref = slot.id.isEmpty ? _timetable!.doc() : _timetable!.doc(slot.id);
      await ref.set(slot.toMap());
    }
  }

  Future<void> deleteTimetableSlot(String id) async {
    _mockTimetable.removeWhere((t) => t.id == id);
    _timetableCtrl.add(List<TimetableSlot>.from(_mockTimetable));
    if (_timetable != null) {
      await _timetable!.doc(id).delete();
    }
  }

  Future<ClassroomAvailability> checkClassroomAvailability(String roomId) async {
    final room = await fetchRoomByRoomId(roomId);
    final roomName = room?.roomName ?? roomId;
    final schedule = await fetchTimetable(roomId: roomId);

    if (schedule.isEmpty) {
      return ClassroomAvailability(
        roomId: roomId,
        roomName: roomName,
        isAvailable: true,
        statusSummary: 'Classroom is currently AVAILABLE (No scheduled sessions)',
        daySchedule: schedule,
      );
    }

    final occupiedSlots = schedule.where((s) => s.isOccupied).toList();
    final now = DateTime.now();
    final hour = now.hour;

    // Simulation logic based on morning / afternoon slot
    TimetableSlot? currentSlot;
    if (hour >= 9 && hour < 11 && occupiedSlots.isNotEmpty) {
      currentSlot = occupiedSlots.first;
    } else if (hour >= 11 && hour < 13 && occupiedSlots.length > 1) {
      currentSlot = occupiedSlots[1];
    }

    if (currentSlot != null) {
      return ClassroomAvailability(
        roomId: roomId,
        roomName: roomName,
        isAvailable: false,
        statusSummary:
            'Classroom is currently OCCUPIED: ${currentSlot.subject} with ${currentSlot.teacherName} (${currentSlot.startTime} - ${currentSlot.endTime})',
        currentLecture:
            '${currentSlot.subject} (${currentSlot.teacherName})',
        nextLectureTime: currentSlot.endTime,
        daySchedule: schedule,
      );
    }

    final nextSlot = occupiedSlots.isNotEmpty ? occupiedSlots.first : null;
    return ClassroomAvailability(
      roomId: roomId,
      roomName: roomName,
      isAvailable: true,
      statusSummary:
          'Classroom is currently AVAILABLE for study or lab work.',
      nextLectureTime: nextSlot?.startTime,
      daySchedule: schedule,
    );
  }
}
