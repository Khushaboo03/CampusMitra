import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/teacher_location.dart';
import '../services/firestore_service.dart';

class TeacherController extends ChangeNotifier {
  TeacherController(this._firestore);

  final FirestoreService _firestore;
  StreamSubscription<TeacherLocation?>? _sub;
  TeacherLocation? location;
  bool loading = true;

  void bind(String teacherId) {
    _sub?.cancel();
    loading = true;
    notifyListeners();
    _sub = _firestore.watchTeacher(teacherId).listen((value) {
      location = value;
      loading = false;
      notifyListeners();
    });
  }

  Future<void> setStatus(String teacherId, String status) {
    return _firestore.updateTeacherStatus(teacherId: teacherId, status: status);
  }

  Future<void> hideLocation(String teacherId) {
    return _firestore.updateTeacherStatus(teacherId: teacherId, status: 'Hidden');
  }

  /// Teacher explicitly SHARES their location — others can see them.
  Future<void> shareLocation(String teacherId) {
    return _firestore.updateTeacherLocationSharing(
      teacherId: teacherId,
      sharingEnabled: true,
    );
  }

  /// Teacher explicitly DENIES location sharing — others cannot see their room.
  Future<void> denyLocationSharing(String teacherId) {
    return _firestore.updateTeacherLocationSharing(
      teacherId: teacherId,
      sharingEnabled: false,
    );
  }

  Future<void> toggleLocationSharing(String teacherId) {
    final current = location?.locationSharingEnabled ?? true;
    return _firestore.updateTeacherLocationSharing(
      teacherId: teacherId,
      sharingEnabled: !current,
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
