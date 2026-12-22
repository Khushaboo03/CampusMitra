class AppConstants {
  static const String appTitle = 'Smart 3D Campus Navigator';

  static const String roomsCollection = 'rooms';
  static const String teacherLocationsCollection = 'teacher_locations';
  static const String qrCheckpointsCollection = 'qr_checkpoints';
  static const String usersCollection = 'users';
  static const String timetableCollection = 'timetable';

  static const String roleStudent = 'Student';
  static const String roleTeacher = 'Teacher';
  static const String roleAdmin = 'Administrator';

  static const List<String> roles = [roleStudent, roleTeacher, roleAdmin];

  static const String statusInCollege = 'In College';
  static const String statusNotInCollege = 'Not in College';
  static const String statusOnLeave = 'On Leave';
  static const String statusHidden = 'Hidden';

  static const List<String> teacherStatuses = [
    statusInCollege,
    statusNotInCollege,
    statusOnLeave,
    statusHidden,
  ];

  static const String unityGameObject = 'FlutterBridge';
  static const String unityPathMethod = 'ReceivePathRequest';
  static const String unityCameraMethod = 'ReceiveCameraCommand';
}
