import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:provider/provider.dart';

import '../../controllers/navigation_controller.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/offline_banner.dart';
import '../../models/campus_location.dart';
import '../../services/location_resolver.dart';
import '../../services/unity_bridge_service.dart';
import '../qr/qr_scanner_screen.dart';

class CampusMapScreen extends StatefulWidget {
  const CampusMapScreen({super.key});

  @override
  State<CampusMapScreen> createState() => _CampusMapScreenState();
}

class _CampusMapScreenState extends State<CampusMapScreen>
    with SingleTickerProviderStateMixin {
  int _currentFloor = 0;
  double _zoomScale = 1.0;
  Offset _panOffset = Offset.zero;
  bool _show3dModel = true;

  // Animated navigation arrows & avatar traversal
  late AnimationController _animController;
  late Animation<double> _animation;
  bool _isNavigating = false;
  bool _hasArrived = false;
  String? _navigationStatusMessage;

  // Coordinate mapping for campus 3D navigation nodes
  static const Map<String, Offset> nodeCoordinates = {
    // Ground / Outdoor Landmarks
    'N001': Offset(185, 502), // Main Gate
    'N002': Offset(180, 420), // Central Plaza
    'N003': Offset(180, 340), // Building A Entrance
    'N050': Offset(77, 397),  // Admin Office
    'N004': Offset(180, 270), // Stairs Ground
    'N005': Offset(180, 200), // Ground Corridor
    'N030': Offset(293, 342), // Library (Building B)
    'N040': Offset(293, 397), // Canteen
    'N060': Offset(293, 337), // Auditorium (Building B Floor 1)

    // Ground Floor Rooms (Floor 0)
    'N_EL_101': Offset(77, 87),   // Power Electronics & Drives Lab
    'N_EL_102': Offset(77, 137),  // Electrical Measurement & Control Lab
    'N_EL_103': Offset(77, 187),  // One Room
    'N_EL_104': Offset(77, 237),  // Switchgear & Protection Lab
    'N_EL_105': Offset(77, 287),  // Analog & Digital Circuit Lab
    'N_EL_106': Offset(77, 337),  // Girls Common Room
    'N_ENT_107': Offset(293, 87),  // PG Classroom
    'N_EL_108': Offset(293, 137),  // Computational Lab
    'N_FAC_GF': Offset(293, 187),  // Faculty Room
    'N_EL_110': Offset(293, 237),  // Electrical Machines - I Lab
    'N_EL_111': Offset(293, 287),  // Electrical Machines - II Lab

    // Floor 1 (Building A)
    'N010': Offset(180, 270),     // Floor 1 Stairs
    'N011': Offset(180, 200),     // Floor 1 Corridor
    'N_AI_201': Offset(77, 95),   // Machine Learning Lab
    'N_AI_202': Offset(77, 155),  // Deep Learning Lab
    'N_CSE_203': Offset(77, 215), // Classroom 8
    'N_ENT_205': Offset(77, 275), // Classroom - 2
    'N_EL_206': Offset(77, 335),  // Classroom - 6
    'N_EL_207': Offset(293, 95),  // HOD Electrical Engg
    'N_CR_208': Offset(293, 155), // Classroom - 7
    'N_AI_209': Offset(293, 215), // Artificial Intelligence Lab
    'N_AI_210': Offset(293, 275), // Data Science Lab

    // Floor 2 (Building A)
    'N020': Offset(180, 270),     // Floor 2 Stairs
    'N021': Offset(180, 200),     // Floor 2 Corridor
    'N_AI_311': Offset(77, 87),   // Classroom - 3
    'N_AI_301': Offset(77, 137),  // Project Lab
    'N_CSE_302': Offset(77, 187), // CSE-302 (C) Classroom - 5
    'N_AI_303': Offset(77, 237),  // Faculty Room
    'N_CSE_304': Offset(77, 287), // CSE-304 (C) Classroom - 6
    'N_CSE_305': Offset(77, 337), // Classroom - 7
    'N_AL_309': Offset(293, 87),  // AL-309 Classroom - 2
    'N_AI_310': Offset(293, 137), // Programming Lab
    'N_CSE_AI_306': Offset(293, 187), // CSE & AI - 306/306A IoT Lab
    'N_DEPT_OFFICE': Offset(293, 237), // Department Office
    'N_AI_307': Offset(293, 287), // Classroom - 1
    'N_AI_308': Offset(293, 337), // HOD Cabin

    // Legacy node compatibility
    'N013': Offset(293, 137),
    'N014': Offset(77, 215),
    'N015': Offset(293, 155),
    'N016': Offset(77, 237),
    'N017': Offset(77, 337),
    'N022': Offset(77, 137),
  };

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _animation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOut,
    )..addListener(() {
        setState(() {});
      })..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          final nav = context.read<NavigationController>();
          setState(() {
            _isNavigating = false;
            _hasArrived = true;
            _navigationStatusMessage =
                '🎉 You have arrived at ${nav.destLabel ?? "Destination"}!';
          });

          // Notify Unity bridge & controllers
          nav.markArrived();
          context.read<UnityBridgeService>().handleUnityMessage(
                '{"type": "ARRIVED", "destination": "${nav.destLabel ?? "destination"}"}',
              );
          showAppSnackBar(context, '🎉 You have arrived!');
        }
      });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _startNavigation() {
    final nav = context.read<NavigationController>();
    if (nav.currentRoute == null && nav.destNode == null) {
      showAppSnackBar(context, 'Select a destination first.', isError: true);
      return;
    }

    final route = nav.currentRoute;
    final startId = nav.startNode ?? 'N001';
    final destId = nav.destNode ?? 'N013';

    context.read<UnityBridgeService>().sendPath(
          startNodeId: startId,
          destinationNodeId: destId,
          nodeIds: route?.nodeIds,
          distance: route?.distance,
          estimatedMinutes: route?.estimatedMinutes,
        );

    nav.startNavigationSession();

    setState(() {
      _isNavigating = true;
      _hasArrived = false;
      _navigationStatusMessage =
          'Navigating to ${nav.destLabel ?? "destination"} along A* route...';
    });

    _animController.forward(from: 0.0);
  }

  void _resetCamera() {
    setState(() {
      _zoomScale = 1.0;
      _panOffset = Offset.zero;
      _hasArrived = false;
      _navigationStatusMessage = null;
    });
    context.read<UnityBridgeService>().sendCameraCommand('RESET_CAMERA');
    showAppSnackBar(context, 'Camera reset to default view.');
  }

  void _zoomIn() {
    setState(() {
      _zoomScale = math.min(2.2, _zoomScale + 0.25);
    });
    context.read<UnityBridgeService>().sendCameraCommand('ZOOM_IN');
  }

  void _zoomOut() {
    setState(() {
      _zoomScale = math.max(0.65, _zoomScale - 0.25);
    });
    context.read<UnityBridgeService>().sendCameraCommand('ZOOM_OUT');
  }

  void _followUser() {
    setState(() {
      _panOffset = const Offset(0, 40);
    });
    context.read<UnityBridgeService>().sendCameraCommand('FOLLOW_USER');
    showAppSnackBar(context, 'Camera focused on your position.');
  }

  static const Map<String, String> _nodeAliases = {
    // Ground Floor
    'el-101': 'N_EL_101',
    'el101': 'N_EL_101',
    'power electronics': 'N_EL_101',
    'power electronics & drives lab': 'N_EL_101',
    'drives lab': 'N_EL_101',
    'el-102': 'N_EL_102',
    'el102': 'N_EL_102',
    'electrical measurement & control lab': 'N_EL_102',
    'el-103': 'N_EL_103',
    'el103': 'N_EL_103',
    'one room': 'N_EL_103',
    'el-104': 'N_EL_104',
    'el104': 'N_EL_104',
    'switch gear & protection lab': 'N_EL_104',
    'switchgear & protection lab': 'N_EL_104',
    'el-105': 'N_EL_105',
    'el105': 'N_EL_105',
    'analong & digital circuit lab': 'N_EL_105',
    'analog & digital circuit lab': 'N_EL_105',
    'el-106': 'N_EL_106',
    'el106': 'N_EL_106',
    'girls common room': 'N_EL_106',
    'ent-107': 'N_ENT_107',
    'ent107': 'N_ENT_107',
    'pg class room': 'N_ENT_107',
    'pg classroom': 'N_ENT_107',
    'el-108': 'N_EL_108',
    'el108': 'N_EL_108',
    'computational lab.': 'N_EL_108',
    'computational lab': 'N_EL_108',
    'faculty room': 'N_FAC_GF',
    'el- 110': 'N_EL_110',
    'el-110': 'N_EL_110',
    'electrical machines. -i lab': 'N_EL_110',
    'electrical machines - i lab': 'N_EL_110',
    'el - 111': 'N_EL_111',
    'el-111': 'N_EL_111',
    '-electrical machines ii lab': 'N_EL_111',
    'electrical machines ii lab': 'N_EL_111',

    // First Floor
    'ai-201': 'N_AI_201',
    'ai201': 'N_AI_201',
    'machine learning lab.': 'N_AI_201',
    'machine learning lab': 'N_AI_201',
    'ai-202': 'N_AI_202',
    'ai202': 'N_AI_202',
    'deep leaming lab.': 'N_AI_202',
    'deep learning lab': 'N_AI_202',
    'cse-203': 'N_CSE_203',
    'cse203': 'N_CSE_203',
    'classroom 8': 'N_CSE_203',
    'ent-205': 'N_ENT_205',
    'ent205': 'N_ENT_205',
    'classroom -2': 'N_ENT_205',
    'el-206': 'N_EL_206',
    'el206': 'N_EL_206',
    'classroom-6': 'N_EL_206',
    'el-207': 'N_EL_207',
    'el207': 'N_EL_207',
    'hod electrical engg': 'N_EL_207',
    'classroom-7': 'N_CR_208',
    'classroom 7': 'N_CR_208',
    'cr-208': 'N_CR_208',
    'ai-209': 'N_AI_209',
    'ai209': 'N_AI_209',
    'artificial intelligence lab': 'N_AI_209',
    'ai-210': 'N_AI_210',
    'ai210': 'N_AI_210',
    'data science lab': 'N_AI_210',

    // Second Floor
    'ai-311': 'N_AI_311',
    'ai311': 'N_AI_311',
    'classroom-3': 'N_AI_311',
    'ai-301': 'N_AI_301',
    'ai301': 'N_AI_301',
    'project lab': 'N_AI_301',
    'cse-302 (c)': 'N_CSE_302',
    'cse-302': 'N_CSE_302',
    'classroom-5': 'N_CSE_302',
    'ai-303': 'N_AI_303',
    'ai303': 'N_AI_303',
    'faculty: room': 'N_AI_303',
    'cse-304 (c)': 'N_CSE_304',
    'cse-304': 'N_CSE_304',
    'cse-305': 'N_CSE_305',
    'al -309': 'N_AL_309',
    'al-309': 'N_AL_309',
    'classroom- 2': 'N_AL_309',
    'ai 310': 'N_AI_310',
    'ai-310': 'N_AI_310',
    'programming lab': 'N_AI_310',
    'cse & ai -306/306a- internet of things lab': 'N_CSE_AI_306',
    'cse & ai -306/306a': 'N_CSE_AI_306',
    'internet of things lab': 'N_CSE_AI_306',
    'department office.': 'N_DEPT_OFFICE',
    'department office': 'N_DEPT_OFFICE',
    'ai-307-classroom -1': 'N_AI_307',
    'ai-307': 'N_AI_307',
    'classroom -1': 'N_AI_307',
    'ai-308-hod cabir': 'N_AI_308',
    'ai-308': 'N_AI_308',
    'hod cabir': 'N_AI_308',
    'hod cabin': 'N_AI_308',

    // Landmarks & Legacy
    'main_gate': 'N001',
    'canteen': 'N040',
    'admin': 'N050',
    'auditorium': 'N060',
    'library': 'N030',
    'cs-lab-1': 'N_EL_108',
    'cs-101': 'N_CSE_203',
    'node_cs_lab_1': 'N013',
    'node_cs_101': 'N014',
    'node_cs_102': 'N015',
    'node_cs_201': 'N022',
    'node_staff_cabin': 'N_AI_303',
    'node_library': 'N030',
    'node_washroom_1': 'N_EL_106',
    'node_cs_entrance': 'N003',
  };

  Offset _resolveNodeCoord(String? nodeId) {
    if (nodeId == null) return const Offset(180, 500);
    final clean = nodeId.trim();
    if (nodeCoordinates.containsKey(clean)) {
      return nodeCoordinates[clean]!;
    }
    final mapped = _nodeAliases[clean.toLowerCase()];
    if (mapped != null && nodeCoordinates.containsKey(mapped)) {
      return nodeCoordinates[mapped]!;
    }
    return const Offset(180, 500);
  }

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationController>();
    final resolver = context.watch<LocationResolver>();
    final locations = resolver.allLocations;

    final startCoord = _resolveNodeCoord(nav.startNode);
    final destCoord = _resolveNodeCoord(nav.destNode);

    // Live avatar interpolated position along A* path
    final currentAvatarPos = _isNavigating
        ? Offset.lerp(startCoord, destCoord, _animation.value) ?? startCoord
        : startCoord;

    final distanceMeters = nav.currentRoute?.distance.toInt() ?? 245;
    final estimatedMin = nav.currentRoute?.estimatedMinutes ?? 3;
    final hasValidDestNode = nav.destNode != null &&
        locations.any((loc) => loc.nodeId == nav.destNode);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus 3D'),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        actions: [
          IconButton(
            tooltip: 'Presentation Mode',
            icon: Icon(
              nav.isPresentationMode ? Icons.slideshow : Icons.slideshow_outlined,
              color: nav.isPresentationMode ? Colors.amberAccent : Colors.white,
            ),
            onPressed: () {
              nav.togglePresentationMode(!nav.isPresentationMode);
              showAppSnackBar(
                context,
                nav.isPresentationMode
                    ? 'Presentation Mode Enabled'
                    : 'Presentation Mode Disabled',
              );
            },
          ),
          IconButton(
            tooltip: 'Settings / QR Checkpoint',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      const QrScannerScreen(mode: QrScanMode.studentLocation),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),

          // Destination Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
            child: DropdownButtonFormField<String>(
              value: hasValidDestNode ? nav.destNode : null,
              hint: const Text('Search destination (e.g. Computer Lab)...'),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: Color(0xFF0F4C81)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: locations.map((loc) {
                return DropdownMenuItem(
                  value: loc.nodeId,
                  child: Text('${loc.name} (${loc.buildingName})'),
                );
              }).toList(),
              onChanged: (nodeId) {
                if (nodeId != null) {
                  final loc = locations.firstWhere((l) => l.nodeId == nodeId);
                  nav.setDestination(
                    nodeId: nodeId,
                    label: loc.name,
                    location: loc,
                  );
                }
              },
            ),
          ),

          // 3D Campus Canvas Area (Section 6)
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1B2234), // 3D dark architectural background
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blueGrey.shade800, width: 1.5),
                boxShadow: const [
                  BoxShadow(color: Colors.black38, blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    // 3D GLB Model View or 2D Interactive Canvas
                    if (_show3dModel)
                      Positioned.fill(
                        child: Stack(
                          children: [
                            const ModelViewer(
                              src: 'assets/3d/Campus_Model.glb',
                              alt: 'Campus 3D Architectural Model',
                              ar: false,
                              autoRotate: true,
                              cameraControls: true,
                              backgroundColor: Color(0xFF1B2234),
                            ),
                            Positioned(
                              bottom: 12,
                              left: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black87,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.touch_app, size: 14, color: Color(0xFF00E5FF)),
                                    SizedBox(width: 6),
                                    Text(
                                      'Touch & drag to rotate 3D model in 360° • Pinch to zoom',
                                      style: TextStyle(color: Colors.white70, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Positioned.fill(
                        child: GestureDetector(
                          onScaleUpdate: (details) {
                            setState(() {
                              _panOffset += details.focalPointDelta;
                            });
                          },
                          child: Transform.translate(
                            offset: _panOffset,
                            child: Transform.scale(
                              scale: _zoomScale,
                              child: CustomPaint(
                                painter: _Campus3DScenePainter(
                                  floor: _currentFloor,
                                  startCoord: startCoord,
                                  destCoord: destCoord,
                                  avatarCoord: currentAvatarPos,
                                  hasRoute: nav.destNode != null,
                                  animationProgress: _animation.value,
                                  isNavigating: _isNavigating,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Top Model & Floor status badge
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _show3dModel ? Icons.apartment : Icons.view_in_ar,
                              size: 14,
                              color: const Color(0xFF00E5FF),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _show3dModel
                                  ? 'Campus 3D Model (Campus_Model.glb)'
                                  : 'Campus Map • ${_currentFloor == 0 ? "Ground Floor" : "Floor $_currentFloor"}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Arrival celebration banner
                    if (_hasArrived)
                      Positioned(
                        top: 50,
                        left: 20,
                        right: 20,
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.green.shade800.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(color: Colors.black38, blurRadius: 8),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Text('🎉', style: TextStyle(fontSize: 24)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'You have arrived at ${nav.destLabel ?? "your destination"}!',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Camera & 3D Model Controls Overlay: [ 3D/Map ] [ + ] [ - ] [ ⟳ ] [ 📍 ]
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Column(
                        children: [
                          _mapIconButton(
                            _show3dModel ? Icons.layers : Icons.view_in_ar,
                            _show3dModel ? 'Switch to Floor Plan' : 'View 3D Model',
                            () => setState(() => _show3dModel = !_show3dModel),
                          ),
                          const SizedBox(height: 6),
                          if (!_show3dModel) ...[
                            _mapIconButton(Icons.add, 'Zoom In', _zoomIn),
                            const SizedBox(height: 6),
                            _mapIconButton(Icons.remove, 'Zoom Out', _zoomOut),
                            const SizedBox(height: 6),
                            _mapIconButton(Icons.refresh, 'Reset Camera', _resetCamera),
                            const SizedBox(height: 6),
                            _mapIconButton(Icons.my_location, 'Follow User', _followUser),
                          ],
                        ],
                      ),
                    ),

                    // Current Floor Selector: [ Ground ] [ 1 ] [ 2 ]
                    if (!_show3dModel)
                      Positioned(
                        left: 12,
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Floor: ',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              _floorChip(0, 'Ground'),
                              _floorChip(1, '1'),
                              _floorChip(2, '2'),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Route Summary Card & Navigation Trigger (Section 5, 6, 11)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F4C81).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.route, color: Color(0xFF0F4C81), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nav.destLabel ?? 'Select a Destination',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              nav.destNode != null
                                  ? 'Route: $distanceMeters m • ~$estimatedMin min walk'
                                  : 'Tap search above or ask chatbot to navigate',
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F4C81),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.navigation, size: 18),
                        label: Text(_isNavigating ? 'Navigating...' : 'Start Navigation'),
                        onPressed: _isNavigating ? null : _startNavigation,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapIconButton(IconData icon, String tooltip, VoidCallback onTap) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.black87,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24),
      ),
      child: IconButton(
        iconSize: 18,
        padding: EdgeInsets.zero,
        tooltip: tooltip,
        icon: Icon(icon, color: Colors.white),
        onPressed: onTap,
      ),
    );
  }

  Widget _floorChip(int floorNum, String label) {
    final isSelected = _currentFloor == floorNum;
    return InkWell(
      onTap: () {
        setState(() => _currentFloor = floorNum);
        context.read<UnityBridgeService>().showFloor(floorNum);
        context.read<NavigationController>().setFloor(floorNum);
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00E5FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.black : Colors.white,
          ),
        ),
      ),
    );
  }
}

// 3D Isometric Campus Scene Painter (Blender model visualizer)
class _Campus3DScenePainter extends CustomPainter {
  _Campus3DScenePainter({
    required this.floor,
    required this.startCoord,
    required this.destCoord,
    required this.avatarCoord,
    required this.hasRoute,
    required this.animationProgress,
    required this.isNavigating,
  });

  final int floor;
  final Offset startCoord;
  final Offset destCoord;
  final Offset avatarCoord;
  final bool hasRoute;
  final double animationProgress;
  final bool isNavigating;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 370.0;
    final scaleY = size.height / 560.0;

    Offset scale(Offset o) => Offset(o.dx * scaleX, o.dy * scaleY);

    // 1. Campus Ground & Roads
    final groundPaint = Paint()..color = const Color(0xFF161E2E);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), groundPaint);

    final roadPaint = Paint()
      ..color = const Color(0xFF263248)
      ..strokeWidth = 24.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Main entrance road & central pathways
    canvas.drawLine(scale(const Offset(180, 520)), scale(const Offset(180, 320)), roadPaint);
    canvas.drawLine(scale(const Offset(80, 420)), scale(const Offset(310, 420)), roadPaint);
    canvas.drawLine(scale(const Offset(180, 320)), scale(const Offset(310, 280)), roadPaint);

    // 2. Render Blender Building Meshes & Floor-wise Rooms Hierarchy
    void drawBuilding(Rect rect, String name, Color baseColor, {int floorsCount = 2}) {
      final scaled = Rect.fromLTRB(
        rect.left * scaleX,
        rect.top * scaleY,
        rect.right * scaleX,
        rect.bottom * scaleY,
      );

      // Building base / floor plan
      final bPaint = Paint()
        ..color = baseColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(RRect.fromRectAndRadius(scaled, const Radius.circular(8)), bPaint);

      final strokePaint = Paint()
        ..color = baseColor.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      canvas.drawRRect(RRect.fromRectAndRadius(scaled, const Radius.circular(8)), strokePaint);

      // Title
      final tp = TextPainter(
        text: TextSpan(
          text: name,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 9.5 * math.min(scaleX, 1.2),
            fontWeight: FontWeight.bold,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: scaled.width - 4);
      tp.paint(canvas, Offset(scaled.center.dx - tp.width / 2, scaled.center.dy - tp.height / 2));
    }

    // Floor-specific Room Layouts
    if (floor == 0) {
      // --- Ground Floor Rooms ---
      drawBuilding(const Rect.fromLTWH(25, 65, 104, 44), 'EL-101\nPower Electronics Lab', Colors.cyan);
      drawBuilding(const Rect.fromLTWH(25, 115, 104, 44), 'EL-102\nElectrical Measurement', Colors.lightBlue);
      drawBuilding(const Rect.fromLTWH(25, 165, 104, 44), 'EL-103\nOne Room', Colors.indigo);
      drawBuilding(const Rect.fromLTWH(25, 215, 104, 44), 'EL-104\nSwitchgear & Protection', Colors.teal);
      drawBuilding(const Rect.fromLTWH(25, 265, 104, 44), 'EL-105\nAnalog & Digital Lab', Colors.blueGrey);
      drawBuilding(const Rect.fromLTWH(25, 315, 104, 44), 'EL-106\nGirls Common Room', Colors.pinkAccent);

      drawBuilding(const Rect.fromLTWH(241, 65, 104, 44), 'ENT-107\nPG Classroom', Colors.purpleAccent);
      drawBuilding(const Rect.fromLTWH(241, 115, 104, 44), 'EL-108\nComputational Lab', Colors.cyan);
      drawBuilding(const Rect.fromLTWH(241, 165, 104, 44), 'Faculty Room\n(Ground Floor)', Colors.teal);
      drawBuilding(const Rect.fromLTWH(241, 215, 104, 44), 'EL-110\nElec Machines - I Lab', Colors.amber);
      drawBuilding(const Rect.fromLTWH(241, 265, 104, 44), 'EL-111\nElec Machines - II Lab', Colors.deepOrange);

      // Ground Floor Landmarks
      drawBuilding(const Rect.fromLTWH(25, 375, 104, 45), 'Administration\n& Principal', Colors.orange);
      drawBuilding(const Rect.fromLTWH(241, 320, 104, 45), 'Central Library\n(Building B)', Colors.purple);
      drawBuilding(const Rect.fromLTWH(241, 375, 104, 45), 'Canteen Block\n& Dining', Colors.amber);
      drawBuilding(const Rect.fromLTWH(130, 480, 110, 45), 'Main Campus\nEntrance Gate', Colors.blue);
    } else if (floor == 1) {
      // --- First Floor Rooms ---
      drawBuilding(const Rect.fromLTWH(25, 70, 104, 50), 'AI-201\nMachine Learning Lab', Colors.cyan);
      drawBuilding(const Rect.fromLTWH(25, 130, 104, 50), 'AI-202\nDeep Learning Lab', Colors.indigoAccent);
      drawBuilding(const Rect.fromLTWH(25, 190, 104, 50), 'CSE-203\nClassroom 8', Colors.indigo);
      drawBuilding(const Rect.fromLTWH(25, 250, 104, 50), 'ENT-205\nClassroom - 2', Colors.purple);
      drawBuilding(const Rect.fromLTWH(25, 310, 104, 50), 'EL-206\nClassroom - 6', Colors.teal);

      drawBuilding(const Rect.fromLTWH(241, 70, 104, 50), 'EL-207\nHOD Electrical Engg', Colors.amber);
      drawBuilding(const Rect.fromLTWH(241, 130, 104, 50), 'CR-208\nClassroom - 7', Colors.blueGrey);
      drawBuilding(const Rect.fromLTWH(241, 190, 104, 50), 'AI-209\nArtificial Intel Lab', Colors.cyanAccent);
      drawBuilding(const Rect.fromLTWH(241, 250, 104, 50), 'AI-210\nData Science Lab', Colors.tealAccent);
      drawBuilding(const Rect.fromLTWH(241, 310, 104, 55), 'Building B\nAuditorium Hall', Colors.purple);
    } else if (floor == 2) {
      // --- Second Floor Rooms ---
      drawBuilding(const Rect.fromLTWH(25, 65, 104, 44), 'AI-311\nClassroom - 3', Colors.indigo);
      drawBuilding(const Rect.fromLTWH(25, 115, 104, 44), 'AI-301\nProject Lab', Colors.cyan);
      drawBuilding(const Rect.fromLTWH(25, 165, 104, 44), 'CSE-302 (C)\nClassroom - 5', Colors.blueGrey);
      drawBuilding(const Rect.fromLTWH(25, 215, 104, 44), 'AI-303\nFaculty Room', Colors.teal);
      drawBuilding(const Rect.fromLTWH(25, 265, 104, 44), 'CSE-304 (C)\nClassroom - 6', Colors.indigoAccent);
      drawBuilding(const Rect.fromLTWH(25, 315, 104, 44), 'CSE-305\nClassroom - 7', Colors.blue);

      drawBuilding(const Rect.fromLTWH(241, 65, 104, 44), 'AL-309\nClassroom - 2', Colors.purple);
      drawBuilding(const Rect.fromLTWH(241, 115, 104, 44), 'AI-310\nProgramming Lab', Colors.cyanAccent);
      drawBuilding(const Rect.fromLTWH(241, 165, 104, 44), 'CSE & AI-306/A\nIoT Lab', Colors.greenAccent);
      drawBuilding(const Rect.fromLTWH(241, 215, 104, 44), 'Department Office\n(Comp & AI)', Colors.orange);
      drawBuilding(const Rect.fromLTWH(241, 265, 104, 44), 'AI-307\nClassroom - 1', Colors.lightBlue);
      drawBuilding(const Rect.fromLTWH(241, 315, 104, 44), 'AI-308\nHOD Cabin', Colors.amber);
    }

    // 3. Render Route with Animated Navigation Arrows (Section 6 & 11)
    if (hasRoute) {
      final s = scale(startCoord);
      final d = scale(destCoord);

      final routePaint = Paint()
        ..color = const Color(0xFF00E5FF)
        ..strokeWidth = 4.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      // Corridor routing path
      final midPoint = Offset(s.dx, d.dy);
      final rPath = Path()
        ..moveTo(s.dx, s.dy)
        ..lineTo(midPoint.dx, midPoint.dy)
        ..lineTo(d.dx, d.dy);

      canvas.drawPath(rPath, routePaint);

      // Draw Animated Navigation Arrows: ➜ ➜ ➜
      final arrowPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      for (double t = 0.15; t <= 0.85; t += 0.25) {
        final arrowT = (t + animationProgress * 0.5) % 1.0;
        final arrowPos = Offset.lerp(s, midPoint, arrowT) ?? s;

        // Draw small directional arrow chevron
        final path = Path()
          ..moveTo(arrowPos.dx - 4, arrowPos.dy - 5)
          ..lineTo(arrowPos.dx + 4, arrowPos.dy)
          ..lineTo(arrowPos.dx - 4, arrowPos.dy + 5)
          ..close();
        canvas.drawPath(path, arrowPaint);
      }

      // 🔴 DESTINATION Marker (Section 6)
      final destPaint = Paint()..color = const Color(0xFFFF1744)..style = PaintingStyle.fill;
      canvas.drawCircle(d, 9, destPaint);
      canvas.drawCircle(
        d,
        15,
        Paint()
          ..color = const Color(0xFFFF1744).withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );

      final destTag = TextPainter(
        text: const TextSpan(
          text: 'DESTINATION',
          style: TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
            backgroundColor: Color(0xFFC62828),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      destTag.paint(canvas, Offset(d.dx - destTag.width / 2, d.dy + 12));
    }

    // 4. 🟢 YOU / User Marker (Section 6)
    final av = scale(avatarCoord);

    // Pulse aura
    canvas.drawCircle(
      av,
      20,
      Paint()
        ..color = const Color(0xFF00E676).withOpacity(0.35)
        ..style = PaintingStyle.fill,
    );

    // Green user avatar circle
    canvas.drawCircle(
      av,
      11,
      Paint()..color = const Color(0xFF00C853)..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      av,
      11,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );

    final userTag = TextPainter(
      text: const TextSpan(
        text: '🟢 YOU',
        style: TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.bold,
          backgroundColor: Color(0xFF1B5E20),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    userTag.paint(canvas, Offset(av.dx - userTag.width / 2, av.dy - 20));
  }

  @override
  bool shouldRepaint(covariant _Campus3DScenePainter oldDelegate) {
    return oldDelegate.floor != floor ||
        oldDelegate.startCoord != startCoord ||
        oldDelegate.destCoord != destCoord ||
        oldDelegate.avatarCoord != avatarCoord ||
        oldDelegate.animationProgress != animationProgress ||
        oldDelegate.isNavigating != isNavigating;
  }
}