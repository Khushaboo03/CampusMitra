import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';

typedef UnityEventHandler = void Function(
  String eventName,
  String? payload,
);

class UnityBridgeService {
  UnityBridgeService() {
    _eventController = StreamController<Map<String, dynamic>>.broadcast();
  }

  late final StreamController<Map<String, dynamic>> _eventController;
  Stream<Map<String, dynamic>> get eventStream => _eventController.stream;

  UnityEventHandler? onEngineEvent;
  bool _isReady = false;

  bool get isReady => _isReady;

  /// Structured path command matching Section 14
  Future<void> sendPath({
    required String startNodeId,
    required String destinationNodeId,
    List<String>? nodeIds,
    double? distance,
    int? estimatedMinutes,
  }) async {
    final payload = {
      'type': 'NAVIGATE',
      'start': startNodeId,
      'destination': destinationNodeId,
      'distance': distance ?? 0.0,
      'estimatedMinutes': estimatedMinutes ?? 1,
      'route': nodeIds ?? [startNodeId, destinationNodeId],
    };

    final jsonStr = jsonEncode(payload);
    debugPrint('[UnityBridgeService] Send Path to Unity: $jsonStr');
    onEngineEvent?.call('ReceivePathRequest', jsonStr);
  }

  /// Structured camera command matching Section 12:
  /// RESET_CAMERA, FOLLOW_USER, FOCUS_DESTINATION, ZOOM_IN, ZOOM_OUT, TOP_VIEW, ISOMETRIC_VIEW
  Future<void> sendCameraCommand(String command) async {
    debugPrint('[UnityBridgeService] Camera Command: $command');
    onEngineEvent?.call('ReceiveCameraCommand', command);
  }

  /// Floor command matching Section 13:
  Future<void> showFloor(int floor) async {
    final payload = jsonEncode({'type': 'SHOW_FLOOR', 'floor': floor});
    debugPrint('[UnityBridgeService] Floor Command: $payload');
    onEngineEvent?.call('ReceiveFloorCommand', payload);
  }

  /// Focus destination command
  Future<void> focusDestination(String destinationId) async {
    final payload = jsonEncode({'type': 'FOCUS_DESTINATION', 'destination': destinationId});
    debugPrint('[UnityBridgeService] Focus Destination: $payload');
    onEngineEvent?.call('ReceiveFocusCommand', payload);
  }

  /// Handles incoming messages from Unity
  void handleUnityMessage(dynamic rawMessage) {
    if (rawMessage == null) return;
    final message = rawMessage.toString().trim();
    if (message.isEmpty) return;

    debugPrint('[UnityBridgeService] Incoming Unity message: $message');

    // Parse JSON or legacy colon-separated message
    try {
      if (message.startsWith('{') && message.endsWith('}')) {
        final decoded = jsonDecode(message) as Map<String, dynamic>;
        final type = decoded['type']?.toString();
        if (type == 'READY') _isReady = true;
        _eventController.add(decoded);
        onEngineEvent?.call(type ?? 'UNKNOWN', jsonEncode(decoded));
        return;
      }
    } catch (e) {
      debugPrint('[UnityBridgeService] Message is not JSON, falling back to string split');
    }

    final parts = message.split(':');
    final eventName = parts.first.trim();
    final payload = parts.length > 1 ? parts.sublist(1).join(':').trim() : null;

    if (eventName == 'READY' || eventName == 'UNITY_READY') {
      _isReady = true;
    }

    _eventController.add({'type': eventName, 'payload': payload});
    onEngineEvent?.call(eventName, payload);
  }

  void markFailed(Object error, StackTrace stackTrace) {
    debugPrint('Unity bridge note: $error\n$stackTrace');
    _eventController.add({'type': 'ERROR', 'error': error.toString()});
  }

  void dispose() {
    onEngineEvent = null;
    _eventController.close();
  }
}