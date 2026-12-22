import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exceptions.dart';
import '../models/app_user.dart';
import 'firestore_service.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    required FirestoreService firestoreService,
    bool isLive = true,
  })  : _firestoreService = firestoreService,
        _auth = _resolveAuth(auth, isLive) {
    _initAuthListener();
  }

  static FirebaseAuth? _resolveAuth(FirebaseAuth? custom, bool isLive) {
    if (custom != null) return custom;
    if (!isLive) return null;
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseAuth.instance;
      }
    } catch (e) {
      debugPrint('AuthService fallback to demo mode: $e');
    }
    return null;
  }

  final FirebaseAuth? _auth;
  final FirestoreService _firestoreService;

  bool get isLive => _auth != null;

  AppUser? _currentAppUser;
  final StreamController<AppUser?> _userCtrl =
      StreamController<AppUser?>.broadcast();

  Stream<AppUser?> appUserStream() => _userCtrl.stream;

  AppUser? get currentAppUser => _currentAppUser;
  User? get currentUser => _auth?.currentUser;

  Stream<User?> authStateChanges() {
    if (_auth != null) {
      return _auth.authStateChanges();
    }
    return const Stream<User?>.empty();
  }

  void _initAuthListener() {
    if (_auth != null) {
      _auth.authStateChanges().listen((user) async {
        if (user == null) {
          if (_currentAppUser != null && !_currentAppUser!.uid.contains('demo')) {
            _currentAppUser = null;
            _userCtrl.add(null);
          }
        } else {
          final profile = await _firestoreService.fetchUser(user.uid) ??
              AppUser(
                uid: user.uid,
                email: user.email ?? '',
                displayName: user.displayName ?? '',
                role: AppConstants.roleStudent,
              );
          _currentAppUser = profile;
          _userCtrl.add(profile);
        }
      });
    }
    // Emit initial null state
    Future.microtask(() => _userCtrl.add(_currentAppUser));
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String department = '',
  }) async {
    final cleanEmail = email.trim();
    final cleanName = name.trim();
    final cleanDept = department.trim();

    if (_auth != null) {
      try {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        final user = credential.user;
        if (user == null) {
          throw AuthAppException('Registration failed. Please try again.');
        }
        await user.updateDisplayName(cleanName);
        final profile = AppUser(
          uid: user.uid,
          email: cleanEmail,
          displayName: cleanName,
          role: role,
          department: cleanDept,
        );
        await _firestoreService.upsertUser(profile);
        if (role == AppConstants.roleTeacher) {
          await _firestoreService.createTeacherProfile(
            teacherId: user.uid,
            name: cleanName,
            department: cleanDept,
          );
        }
        _currentAppUser = profile;
        _userCtrl.add(profile);
        return profile;
      } on FirebaseAuthException catch (e) {
        // If placeholder API key or network error, fallback gracefully
        if (e.code == 'api-key-not-valid' ||
            e.code == 'app-not-authorized' ||
            e.message?.contains('API key') == true) {
          debugPrint('Firebase register using offline fallback: ${e.code}');
        } else {
          throw AuthAppException(_mapAuthError(e), code: e.code);
        }
      } catch (e, st) {
        debugPrint('register error: $e\n$st');
        if (e is AuthAppException) rethrow;
      }
    }

    // Offline / Demo registration
    final uid = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final profile = AppUser(
      uid: uid,
      email: cleanEmail,
      displayName: cleanName,
      role: role,
      department: cleanDept,
    );
    await _firestoreService.upsertUser(profile);
    if (role == AppConstants.roleTeacher) {
      await _firestoreService.createTeacherProfile(
        teacherId: uid,
        name: cleanName,
        department: cleanDept,
      );
    }
    _currentAppUser = profile;
    _userCtrl.add(profile);
    return profile;
  }

  Future<void> login({required String email, required String password}) async {
    final cleanEmail = email.trim().toLowerCase();

    // Check demo shortcuts first
    if (cleanEmail == 'student@campus.edu') {
      await loginDemo(AppConstants.roleStudent);
      return;
    } else if (cleanEmail == 'ayesha@campus.edu' ||
        cleanEmail == 'teacher@campus.edu') {
      await loginDemo(AppConstants.roleTeacher);
      return;
    } else if (cleanEmail == 'admin@campus.edu') {
      await loginDemo(AppConstants.roleAdmin);
      return;
    }

    if (_auth != null) {
      try {
        await _auth.signInWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        return;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'api-key-not-valid' ||
            e.code == 'app-not-authorized' ||
            e.message?.contains('API key') == true) {
          debugPrint('Firebase login using offline fallback: ${e.code}');
        } else {
          throw AuthAppException(_mapAuthError(e), code: e.code);
        }
      } catch (e, st) {
        debugPrint('login error: $e\n$st');
        if (e is AuthAppException) rethrow;
      }
    }

    // Offline fallback: check if user exists in Firestore
    final user = await _firestoreService.fetchUser(cleanEmail);
    if (user != null) {
      _currentAppUser = user;
      _userCtrl.add(user);
      return;
    }

    // Automatically create a session for valid email if in demo/offline mode
    final fallbackUser = AppUser(
      uid: cleanEmail.replaceAll('@', '_').replaceAll('.', '_'),
      email: cleanEmail,
      displayName: cleanEmail.split('@').first,
      role: AppConstants.roleStudent,
    );
    await _firestoreService.upsertUser(fallbackUser);
    _currentAppUser = fallbackUser;
    _userCtrl.add(fallbackUser);
  }

  Future<void> loginDemo(String role) async {
    AppUser user;
    switch (role) {
      case AppConstants.roleTeacher:
        user = (await _firestoreService.fetchUser('teacher-ayesha-khan')) ??
            const AppUser(
              uid: 'teacher-ayesha-khan',
              email: 'ayesha@campus.edu',
              displayName: 'Dr. Ayesha Khan',
              role: AppConstants.roleTeacher,
              department: 'Computer Engineering',
            );
        break;
      case AppConstants.roleAdmin:
        user = (await _firestoreService.fetchUser('admin-demo')) ??
            const AppUser(
              uid: 'admin-demo',
              email: 'admin@campus.edu',
              displayName: 'System Administrator',
              role: AppConstants.roleAdmin,
              department: 'Campus Administration',
            );
        break;
      default:
        user = (await _firestoreService.fetchUser('student-demo')) ??
            const AppUser(
              uid: 'student-demo',
              email: 'student@campus.edu',
              displayName: 'Alex Johnson (Student)',
              role: AppConstants.roleStudent,
              department: 'Computer Engineering',
            );
        break;
    }

    await _firestoreService.upsertUser(user);
    _currentAppUser = user;
    _userCtrl.add(user);
  }

  Future<void> logout() async {
    _currentAppUser = null;
    _userCtrl.add(null);
    if (_auth != null) {
      try {
        await _auth.signOut();
      } catch (e) {
        debugPrint('Firebase signout note: $e');
      }
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found for this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait and try again.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}
