import 'dart:async';

import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    required AuthService authService,
    required FirestoreService firestoreService,
  })  : _authService = authService,
        _firestoreService = firestoreService {
    profile = _authService.currentAppUser;
    loading = false;
    _authSub = _authService.appUserStream().listen(_onAppUser);
  }

  final AuthService _authService;
  final FirestoreService _firestoreService;
  StreamSubscription<AppUser?>? _authSub;
  StreamSubscription<AppUser?>? _profileSub;

  AppUser? profile;
  bool loading = true;
  String? errorMessage;

  Future<void> _onAppUser(AppUser? user) async {
    await _profileSub?.cancel();
    if (user == null) {
      profile = null;
      loading = false;
      notifyListeners();
      return;
    }

    profile = user;
    loading = false;
    notifyListeners();

    // Live sync with Firestore user document
    _profileSub = _firestoreService.watchUser(user.uid).listen((updated) {
      if (updated != null) {
        profile = updated;
        notifyListeners();
      }
    });
  }

  Future<void> login(String email, String password) async {
    errorMessage = null;
    loading = true;
    notifyListeners();
    try {
      await _authService.login(email: email, password: password);
    } catch (e) {
      errorMessage = e.toString();
      loading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> loginDemo(String role) async {
    errorMessage = null;
    loading = true;
    notifyListeners();
    try {
      await _authService.loginDemo(role);
    } catch (e) {
      errorMessage = e.toString();
      loading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String department = '',
  }) async {
    errorMessage = null;
    loading = true;
    notifyListeners();
    try {
      await _authService.register(
        name: name,
        email: email,
        password: password,
        role: role,
        department: department,
      );
    } catch (e) {
      errorMessage = e.toString();
      loading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateProfile({
    required String displayName,
    required String department,
  }) async {
    if (profile == null) return;
    errorMessage = null;
    notifyListeners();
    try {
      await _firestoreService.updateUserProfile(
        uid: profile!.uid,
        displayName: displayName,
        department: department,
      );
      profile = profile!.copyWith(
        displayName: displayName,
        department: department,
      );
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    profile = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
