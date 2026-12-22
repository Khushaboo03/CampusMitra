import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/connectivity_service.dart';

class ConnectivityController extends ChangeNotifier {
  ConnectivityController(this._service) {
    _init();
  }

  final ConnectivityService _service;
  StreamSubscription<bool>? _sub;
  bool isOnline = true;

  Future<void> _init() async {
    try {
      isOnline = await _service.currentStatus();
      notifyListeners();
      _service.start();
      _sub = _service.isOnlineStream.listen((online) {
        if (isOnline == online) return;
        isOnline = online;
        notifyListeners();
      });
    } catch (e, st) {
      debugPrint('connectivity init failed: $e\n$st');
      isOnline = true;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _service.dispose();
    super.dispose();
  }
}
