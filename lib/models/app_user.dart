import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.department = '',
  });

  final String uid;
  final String email;
  final String displayName;
  final String role;
  final String department;

  bool get isStudent => role == AppConstants.roleStudent;
  bool get isTeacher => role == AppConstants.roleTeacher;
  bool get isAdmin => role == AppConstants.roleAdmin;

  AppUser copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? role,
    String? department,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      department: department ?? this.department,
    );
  }

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUser(
      uid: doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['display_name'] as String? ?? '',
      role: data['role'] as String? ?? AppConstants.roleStudent,
      department: data['department'] as String? ?? '',
    );
  }

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      email: data['email'] as String? ?? '',
      displayName: data['display_name'] as String? ?? '',
      role: data['role'] as String? ?? AppConstants.roleStudent,
      department: data['department'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'email': email,
        'display_name': displayName,
        'role': role,
        'department': department,
      };
}
