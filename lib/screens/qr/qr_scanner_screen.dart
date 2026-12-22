import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/navigation_controller.dart';
import '../../core/errors/app_exceptions.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../models/campus_location.dart';
import '../../models/room.dart';
import '../../services/firestore_service.dart';
import '../../services/location_resolver.dart';
import '../../services/qr_parser_service.dart';

enum QrScanMode { studentLocation, teacherRoom, auto }

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key, this.mode = QrScanMode.auto});

  final QrScanMode mode;

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final _parser = QrParserService();
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _handling = false;
  bool _permissionChecking = true;
  String? _permissionError;
  Future<List<Room>>? _roomsFuture;
  String? _selectedLocationId;

  bool get _isTeacherFlow {
    final user = context.read<AuthController>().profile;
    return widget.mode == QrScanMode.teacherRoom ||
        (widget.mode == QrScanMode.auto && user?.isTeacher == true);
  }

  @override
  void initState() {
    super.initState();
    _requestCameraPermission();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.watch<AuthController>().profile;
    final isTeacherFlow = widget.mode == QrScanMode.teacherRoom ||
        (widget.mode == QrScanMode.auto && user?.isTeacher == true);
    if (isTeacherFlow && _roomsFuture == null) {
      _roomsFuture = context.read<FirestoreService>().fetchRooms();
    }
  }

  Future<void> _requestCameraPermission() async {
    if (mounted) {
      setState(() {
        _permissionChecking = true;
        _permissionError = null;
      });
    }

    try {
      final status = await Permission.camera.request();
      if (!mounted) return;
      setState(() {
        _permissionChecking = false;
        _permissionError = status.isGranted
            ? null
            : 'Camera permission is required to scan campus QR codes. Please allow camera access and try again.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _permissionChecking = false;
        _permissionError = 'Unable to request camera permission: $e';
      });
    }
  }

  Future<void> _processRawPayload(String raw) async {
    if (_handling) return;
    _handling = true;
    try {
      final parsed = _parser.parse(raw);
      if (parsed.kind == QrKind.location) {
        await _handleLocation(parsed);
      } else {
        await _handleRoom(parsed);
      }
    } on QrAppException catch (e) {
      if (mounted) {
        await showAppAlert(context, title: 'Invalid QR code', message: e.message);
      }
    } catch (e) {
      if (mounted) {
        await showAppAlert(
          context,
          title: 'Scan failed',
          message: e.toString(),
        );
      }
    } finally {
      if (mounted) setState(() => _handling = false);
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (capture.barcodes.isEmpty) return;
    final raw = capture.barcodes.first.rawValue;
    if (raw == null || raw.isEmpty) return;
    await _processRawPayload(raw);
  }

  Future<void> _handleLocation(ParsedQr parsed) async {
    final firestore = context.read<FirestoreService>();
    final nav = context.read<NavigationController>();
    final checkpoint = await firestore.fetchCheckpointByPayload(parsed.raw);
    final nodeId = checkpoint?.unityNodeId.isNotEmpty == true
        ? checkpoint!.unityNodeId
        : parsed.value;
    final name = checkpoint?.checkpointName ?? parsed.value;
    nav.setStart(nodeId: nodeId, label: name);
    if (!mounted) return;
    showAppSnackBar(context, 'Location set to: $name');
    Navigator.of(context).pop(true);
  }

  Future<void> _handleRoom(ParsedQr parsed) async {
    final user = context.read<AuthController>().profile;
    final isTeacherFlow = widget.mode == QrScanMode.teacherRoom ||
        (widget.mode == QrScanMode.auto && user?.isTeacher == true);
    if (!isTeacherFlow) {
      throw QrAppException(
        'This QR updates a staff room location. Students should scan CAMPUS:LOC checkpoint codes.',
      );
    }
    if (user == null || !user.isTeacher) {
      throw QrAppException(
        'Only teachers can update room location via room QR codes.',
      );
    }
    final firestore = context.read<FirestoreService>();
    final room = await firestore.fetchRoomByRoomId(parsed.value);
    if (room == null) {
      throw QrAppException('Room ${parsed.value} was not found in Firestore.');
    }
    // Store both roomId AND roomName so the Faculty Finder shows the proper room label
    await firestore.updateTeacherRoom(
      teacherId: user.uid,
      roomId: room.roomId,
      roomName: room.roomName,
    );
    if (!mounted) return;
    // Show a confirmation dialog so the teacher knows their location was stored
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Color(0xFF22C55E), size: 28),
            SizedBox(width: 8),
            Text('Location Updated!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You are now checked in at:',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.place_rounded,
                      color: Color(0xFF16A34A), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${room.roomName} (${room.roomId})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF166534),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Students and colleagues can now find you here if your location sharing is enabled.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F4C81),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Great!'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  Widget _buildManualLocationPicker() {
    if (_isTeacherFlow) {
      return FutureBuilder<List<Room>>(
        future: _roomsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LinearProgressIndicator();
          }
          if (snapshot.hasError) {
            return Text('Could not load rooms: ${snapshot.error}');
          }

          final uniqueRooms = <String, Room>{};
          for (final room in snapshot.data ?? []) {
            if (room.roomId.trim().isNotEmpty) {
              uniqueRooms.putIfAbsent(room.roomId, () => room);
            }
          }
          final rooms = uniqueRooms.values.toList();
          if (rooms.isEmpty) {
            return const Text('No campus rooms are available to select.');
          }
          final selectedExists =
              rooms.any((room) => room.roomId == _selectedLocationId);

          return DropdownButtonFormField<String>(
            initialValue: selectedExists ? _selectedLocationId : null,
            decoration: const InputDecoration(
              labelText: 'Select your current room',
              prefixIcon: Icon(Icons.meeting_room),
              border: OutlineInputBorder(),
            ),
            items: rooms
                .map(
                  (room) => DropdownMenuItem(
                    value: room.roomId,
                    child: Text('${room.roomId} · ${room.roomName}'),
                  ),
                )
                .toList(),
            onChanged: (value) =>
                setState(() => _selectedLocationId = value),
          );
        },
      );
    }

    final uniqueLocations = <String, CampusLocation>{};
    for (final location
        in context.watch<LocationResolver>().allLocations) {
      if (location.id.trim().isNotEmpty) {
        uniqueLocations.putIfAbsent(location.id, () => location);
      }
    }
    final locations = uniqueLocations.values.toList();
    if (locations.isEmpty) {
      return const Text('No campus locations are available to select.');
    }
    final selectedExists =
        locations.any((location) => location.id == _selectedLocationId);

    return DropdownButtonFormField<String>(
      initialValue: selectedExists ? _selectedLocationId : null,
      decoration: const InputDecoration(
        labelText: 'Select your current location',
        prefixIcon: Icon(Icons.place),
        border: OutlineInputBorder(),
      ),
      items: locations
          .map(
            (location) => DropdownMenuItem(
              value: location.id,
              child: Text(
                '${location.name} · Floor ${location.floor}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: (value) => setState(() => _selectedLocationId = value),
    );
  }

  Future<void> _setManualLocation() async {
    if (_selectedLocationId == null) {
      showAppSnackBar(context, 'Select a location first.', isError: true);
      return;
    }

    final user = context.read<AuthController>().profile;
    final firestore = context.read<FirestoreService>();
    final locationResolver = context.read<LocationResolver>();
    final navigationController = context.read<NavigationController>();

    try {
      if (_isTeacherFlow) {
        if (user == null || !user.isTeacher) {
          throw QrAppException(
            'Only teachers can update their room location.',
          );
        }

        Room? selectedRoom;
        for (final room in await firestore.fetchRooms()) {
          if (room.roomId == _selectedLocationId) {
            selectedRoom = room;
            break;
          }
        }
        if (!mounted) return;
        if (selectedRoom == null) {
          throw QrAppException('The selected room is no longer available.');
        }

        await firestore.updateTeacherRoom(
              teacherId: user.uid,
              roomId: selectedRoom.roomId,
              roomName: selectedRoom.roomName,
            );
        if (!mounted) return;
        showAppSnackBar(context, 'Location set to ${selectedRoom.roomName}.');
      } else {
        CampusLocation? selectedLocation;
        for (final location
            in locationResolver.allLocations) {
          if (location.id == _selectedLocationId) {
            selectedLocation = location;
            break;
          }
        }
        if (selectedLocation == null) {
          throw QrAppException('The selected location is no longer available.');
        }

        navigationController.setStart(
              nodeId: selectedLocation.nodeId,
              label: selectedLocation.name,
            );
        if (!mounted) return;
        showAppSnackBar(
          context,
          'Starting location set to ${selectedLocation.name}.',
        );
      }

      if (mounted) Navigator.of(context).pop(true);
    } on QrAppException catch (e) {
      if (mounted) {
        showAppSnackBar(context, e.message, isError: true);
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Could not set location: $e', isError: true);
      }
    }
  }

  Widget _buildManualLocationPanel() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildManualLocationPicker(),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _selectedLocationId == null
                    ? null
                    : _setManualLocation,
                icon: const Icon(Icons.check),
                label: const Text('Set selected location'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_permissionChecking) {
      return Scaffold(
        appBar: AppBar(title: const Text('QR Code Scanner')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_permissionError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('QR Code Scanner')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.camera_alt_outlined, size: 56, color: Colors.blueGrey),
                const SizedBox(height: 16),
                Text(_permissionError!, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                _buildManualLocationPanel(),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Try Camera Again'),
                  onPressed: _requestCameraPermission,
                ),
                TextButton.icon(
                  onPressed: openAppSettings,
                  icon: const Icon(Icons.settings),
                  label: const Text('Open Camera Settings'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Scanner'),
        actions: [
          IconButton(
            tooltip: 'Toggle Flashlight',
            icon: const Icon(Icons.flash_on),
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: _buildManualLocationPanel(),
          ),
        ],
      ),
    );
  }
}
