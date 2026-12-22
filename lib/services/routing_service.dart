import 'dart:math' as math;
import '../models/navigation_edge.dart';
import '../models/navigation_node.dart';
import '../models/navigation_route.dart';

class RoutingService {
  RoutingService({
    List<NavigationNode>? customNodes,
    List<NavigationEdge>? customEdges,
  }) {
    if (customNodes != null && customEdges != null) {
      _nodes.addAll({for (var n in customNodes) n.id: n});
      _edges.addAll(customEdges);
    } else {
      _initDefaultGraph();
    }
  }

  final Map<String, NavigationNode> _nodes = {};
  final List<NavigationEdge> _edges = [];

  Map<String, NavigationNode> get nodes => Map.unmodifiable(_nodes);
  List<NavigationEdge> get edges => List.unmodifiable(_edges);

  void _initDefaultGraph() {
    // 1. Nodes
    final defaultNodes = [
      // Ground / Outdoor Landmarks
      const NavigationNode(
        id: 'N001',
        name: 'Main Campus Entrance Gate',
        building: 'Campus Grounds',
        floor: 0,
        x: 0,
        y: 0,
        z: 0,
        isEntrance: true,
      ),
      const NavigationNode(
        id: 'N002',
        name: 'Central Plaza Crossroads',
        building: 'Campus Grounds',
        floor: 0,
        x: 45,
        y: 0,
        z: 10,
      ),
      const NavigationNode(
        id: 'N003',
        name: 'Building A Main Entrance',
        building: 'Building A',
        floor: 0,
        x: 75,
        y: 0,
        z: 25,
        isEntrance: true,
      ),
      const NavigationNode(
        id: 'N050',
        name: 'Administration & Principal Office',
        building: 'Building A',
        floor: 0,
        x: 90,
        y: 0,
        z: 20,
      ),
      const NavigationNode(
        id: 'N004',
        name: 'Building A Ground Staircase',
        building: 'Building A',
        floor: 0,
        x: 80,
        y: 0,
        z: 35,
        isStairs: true,
      ),
      const NavigationNode(
        id: 'N005',
        name: 'Ground Floor Main Corridor Junction',
        building: 'Building A',
        floor: 0,
        x: 80,
        y: 0,
        z: 45,
      ),
      const NavigationNode(
        id: 'N030',
        name: 'Central Campus Library (Bldg B)',
        building: 'Building B',
        floor: 0,
        x: 35,
        y: 0,
        z: 75,
        isEntrance: true,
      ),
      const NavigationNode(
        id: 'N040',
        name: 'Campus Cafeteria & Canteen',
        building: 'Canteen Block',
        floor: 0,
        x: 110,
        y: 0,
        z: 85,
        isEntrance: true,
      ),

      // --- Ground Floor Rooms (Floor 0) ---
      const NavigationNode(
        id: 'N_EL_101',
        name: 'EL-101 Power Electronics & Drives Lab',
        building: 'Building A',
        floor: 0,
        x: 60,
        y: 0,
        z: 50,
      ),
      const NavigationNode(
        id: 'N_EL_102',
        name: 'EL-102 Electrical Measurement & Control Lab',
        building: 'Building A',
        floor: 0,
        x: 60,
        y: 0,
        z: 58,
      ),
      const NavigationNode(
        id: 'N_EL_103',
        name: 'EL-103 One Room',
        building: 'Building A',
        floor: 0,
        x: 60,
        y: 0,
        z: 66,
      ),
      const NavigationNode(
        id: 'N_EL_104',
        name: 'EL-104 Switchgear & Protection Lab',
        building: 'Building A',
        floor: 0,
        x: 60,
        y: 0,
        z: 74,
      ),
      const NavigationNode(
        id: 'N_EL_105',
        name: 'EL-105 Analog & Digital Circuit Lab',
        building: 'Building A',
        floor: 0,
        x: 60,
        y: 0,
        z: 82,
      ),
      const NavigationNode(
        id: 'N_EL_106',
        name: 'EL-106 Girls Common Room',
        building: 'Building A',
        floor: 0,
        x: 60,
        y: 0,
        z: 90,
      ),
      const NavigationNode(
        id: 'N_ENT_107',
        name: 'ENT-107 PG Classroom',
        building: 'Building A',
        floor: 0,
        x: 100,
        y: 0,
        z: 50,
      ),
      const NavigationNode(
        id: 'N_EL_108',
        name: 'EL-108 Computational Lab',
        building: 'Building A',
        floor: 0,
        x: 100,
        y: 0,
        z: 58,
      ),
      const NavigationNode(
        id: 'N_FAC_GF',
        name: 'Faculty Room (Ground Floor)',
        building: 'Building A',
        floor: 0,
        x: 100,
        y: 0,
        z: 66,
      ),
      const NavigationNode(
        id: 'N_EL_110',
        name: 'EL-110 Electrical Machines - I Lab',
        building: 'Building A',
        floor: 0,
        x: 100,
        y: 0,
        z: 74,
      ),
      const NavigationNode(
        id: 'N_EL_111',
        name: 'EL-111 Electrical Machines - II Lab',
        building: 'Building A',
        floor: 0,
        x: 100,
        y: 0,
        z: 82,
      ),

      // --- Floor 1 (Building A) ---
      const NavigationNode(
        id: 'N010',
        name: 'Building A Floor 1 Stair Landing',
        building: 'Building A',
        floor: 1,
        x: 80,
        y: 4,
        z: 35,
        isStairs: true,
      ),
      const NavigationNode(
        id: 'N011',
        name: 'Floor 1 Main Corridor Junction',
        building: 'Building A',
        floor: 1,
        x: 80,
        y: 4,
        z: 45,
      ),
      const NavigationNode(
        id: 'N_AI_201',
        name: 'AI-201 Machine Learning Lab',
        building: 'Building A',
        floor: 1,
        x: 60,
        y: 4,
        z: 50,
      ),
      const NavigationNode(
        id: 'N_AI_202',
        name: 'AI-202 Deep Learning Lab',
        building: 'Building A',
        floor: 1,
        x: 60,
        y: 4,
        z: 60,
      ),
      const NavigationNode(
        id: 'N_CSE_203',
        name: 'CSE-203 Classroom 8',
        building: 'Building A',
        floor: 1,
        x: 60,
        y: 4,
        z: 70,
      ),
      const NavigationNode(
        id: 'N_ENT_205',
        name: 'ENT-205 Classroom - 2',
        building: 'Building A',
        floor: 1,
        x: 60,
        y: 4,
        z: 80,
      ),
      const NavigationNode(
        id: 'N_EL_206',
        name: 'EL-206 Classroom - 6',
        building: 'Building A',
        floor: 1,
        x: 60,
        y: 4,
        z: 90,
      ),
      const NavigationNode(
        id: 'N_EL_207',
        name: 'EL-207 HOD Electrical Engg',
        building: 'Building A',
        floor: 1,
        x: 100,
        y: 4,
        z: 50,
      ),
      const NavigationNode(
        id: 'N_CR_208',
        name: 'Classroom - 7 (CR-208)',
        building: 'Building A',
        floor: 1,
        x: 100,
        y: 4,
        z: 60,
      ),
      const NavigationNode(
        id: 'N_AI_209',
        name: 'AI-209 Artificial Intelligence Lab',
        building: 'Building A',
        floor: 1,
        x: 100,
        y: 4,
        z: 70,
      ),
      const NavigationNode(
        id: 'N_AI_210',
        name: 'AI-210 Data Science Lab',
        building: 'Building A',
        floor: 1,
        x: 100,
        y: 4,
        z: 80,
      ),
      const NavigationNode(
        id: 'N060',
        name: 'College Main Auditorium',
        building: 'Building B',
        floor: 1,
        x: 35,
        y: 4,
        z: 85,
      ),

      // --- Floor 2 (Building A) ---
      const NavigationNode(
        id: 'N020',
        name: 'Building A Floor 2 Stair Landing',
        building: 'Building A',
        floor: 2,
        x: 80,
        y: 8,
        z: 35,
        isStairs: true,
      ),
      const NavigationNode(
        id: 'N021',
        name: 'Floor 2 Main Corridor Junction',
        building: 'Building A',
        floor: 2,
        x: 80,
        y: 8,
        z: 45,
      ),
      const NavigationNode(
        id: 'N_AI_311',
        name: 'AI-311 Classroom - 3',
        building: 'Building A',
        floor: 2,
        x: 60,
        y: 8,
        z: 48,
      ),
      const NavigationNode(
        id: 'N_AI_301',
        name: 'AI-301 Project Lab',
        building: 'Building A',
        floor: 2,
        x: 60,
        y: 8,
        z: 56,
      ),
      const NavigationNode(
        id: 'N_CSE_302',
        name: 'CSE-302 (C) Classroom - 5',
        building: 'Building A',
        floor: 2,
        x: 60,
        y: 8,
        z: 64,
      ),
      const NavigationNode(
        id: 'N_AI_303',
        name: 'AI-303 Faculty Room',
        building: 'Building A',
        floor: 2,
        x: 60,
        y: 8,
        z: 72,
      ),
      const NavigationNode(
        id: 'N_CSE_304',
        name: 'CSE-304 (C) Classroom - 6',
        building: 'Building A',
        floor: 2,
        x: 60,
        y: 8,
        z: 80,
      ),
      const NavigationNode(
        id: 'N_CSE_305',
        name: 'CSE-305 Classroom - 7',
        building: 'Building A',
        floor: 2,
        x: 60,
        y: 8,
        z: 88,
      ),
      const NavigationNode(
        id: 'N_AL_309',
        name: 'AL-309 Classroom - 2',
        building: 'Building A',
        floor: 2,
        x: 100,
        y: 8,
        z: 48,
      ),
      const NavigationNode(
        id: 'N_AI_310',
        name: 'AI-310 Programming Lab',
        building: 'Building A',
        floor: 2,
        x: 100,
        y: 8,
        z: 56,
      ),
      const NavigationNode(
        id: 'N_CSE_AI_306',
        name: 'CSE & AI - 306/306A Internet of Things Lab',
        building: 'Building A',
        floor: 2,
        x: 100,
        y: 8,
        z: 64,
      ),
      const NavigationNode(
        id: 'N_DEPT_OFFICE',
        name: 'Department Office',
        building: 'Building A',
        floor: 2,
        x: 100,
        y: 8,
        z: 72,
      ),
      const NavigationNode(
        id: 'N_AI_307',
        name: 'AI-307 Classroom - 1',
        building: 'Building A',
        floor: 2,
        x: 100,
        y: 8,
        z: 80,
      ),
      const NavigationNode(
        id: 'N_AI_308',
        name: 'AI-308 HOD Cabin',
        building: 'Building A',
        floor: 2,
        x: 100,
        y: 8,
        z: 88,
      ),

      // Compatibility nodes
      const NavigationNode(
        id: 'N013',
        name: 'Computer Laboratory 1',
        building: 'Building A',
        floor: 0,
        x: 100,
        y: 0,
        z: 58,
      ),
      const NavigationNode(
        id: 'N014',
        name: 'CS Classroom 101',
        building: 'Building A',
        floor: 1,
        x: 60,
        y: 4,
        z: 70,
      ),
      const NavigationNode(
        id: 'N022',
        name: 'Advanced Computing Lab 201',
        building: 'Building A',
        floor: 2,
        x: 60,
        y: 8,
        z: 56,
      ),
    ];

    for (final node in defaultNodes) {
      _nodes[node.id] = node;
    }

    // 2. Edges (Bi-directional graph)
    // Outdoor campus grounds
    _addEdge('N001', 'N002', 50.0, edgeType: 'outdoor');
    _addEdge('N002', 'N003', 38.0, edgeType: 'outdoor');
    _addEdge('N002', 'N030', 65.0, edgeType: 'outdoor');
    _addEdge('N002', 'N040', 80.0, edgeType: 'outdoor');
    _addEdge('N003', 'N050', 16.0, edgeType: 'corridor');
    _addEdge('N003', 'N004', 18.0, edgeType: 'corridor');
    _addEdge('N004', 'N005', 12.0, edgeType: 'corridor');

    // Ground Floor Corridor connections
    _addEdge('N005', 'N_EL_101', 14.0, edgeType: 'corridor');
    _addEdge('N005', 'N_EL_102', 16.0, edgeType: 'corridor');
    _addEdge('N005', 'N_EL_103', 18.0, edgeType: 'corridor');
    _addEdge('N005', 'N_EL_104', 20.0, edgeType: 'corridor');
    _addEdge('N005', 'N_EL_105', 22.0, edgeType: 'corridor');
    _addEdge('N005', 'N_EL_106', 24.0, edgeType: 'corridor');
    _addEdge('N005', 'N_ENT_107', 14.0, edgeType: 'corridor');
    _addEdge('N005', 'N_EL_108', 16.0, edgeType: 'corridor');
    _addEdge('N005', 'N_FAC_GF', 18.0, edgeType: 'corridor');
    _addEdge('N005', 'N_EL_110', 20.0, edgeType: 'corridor');
    _addEdge('N005', 'N_EL_111', 22.0, edgeType: 'corridor');
    _addEdge('N005', 'N013', 16.0, edgeType: 'corridor');

    // Vertical stairs connections
    _addEdge('N004', 'N010', 15.0, edgeType: 'stairs', isAccessible: false);
    _addEdge('N010', 'N020', 15.0, edgeType: 'stairs', isAccessible: false);

    // Floor 1 corridor network
    _addEdge('N010', 'N011', 12.0, edgeType: 'corridor');
    _addEdge('N011', 'N_AI_201', 14.0, edgeType: 'corridor');
    _addEdge('N011', 'N_AI_202', 16.0, edgeType: 'corridor');
    _addEdge('N011', 'N_CSE_203', 18.0, edgeType: 'corridor');
    _addEdge('N011', 'N_ENT_205', 20.0, edgeType: 'corridor');
    _addEdge('N011', 'N_EL_206', 22.0, edgeType: 'corridor');
    _addEdge('N011', 'N_EL_207', 14.0, edgeType: 'corridor');
    _addEdge('N011', 'N_CR_208', 16.0, edgeType: 'corridor');
    _addEdge('N011', 'N_AI_209', 18.0, edgeType: 'corridor');
    _addEdge('N011', 'N_AI_210', 20.0, edgeType: 'corridor');
    _addEdge('N011', 'N014', 18.0, edgeType: 'corridor');

    // Floor 2 corridor network
    _addEdge('N020', 'N021', 12.0, edgeType: 'corridor');
    _addEdge('N021', 'N_AI_311', 14.0, edgeType: 'corridor');
    _addEdge('N021', 'N_AI_301', 16.0, edgeType: 'corridor');
    _addEdge('N021', 'N_CSE_302', 18.0, edgeType: 'corridor');
    _addEdge('N021', 'N_AI_303', 20.0, edgeType: 'corridor');
    _addEdge('N021', 'N_CSE_304', 22.0, edgeType: 'corridor');
    _addEdge('N021', 'N_CSE_305', 24.0, edgeType: 'corridor');
    _addEdge('N021', 'N_AL_309', 14.0, edgeType: 'corridor');
    _addEdge('N021', 'N_AI_310', 16.0, edgeType: 'corridor');
    _addEdge('N021', 'N_CSE_AI_306', 18.0, edgeType: 'corridor');
    _addEdge('N021', 'N_DEPT_OFFICE', 20.0, edgeType: 'corridor');
    _addEdge('N021', 'N_AI_307', 22.0, edgeType: 'corridor');
    _addEdge('N021', 'N_AI_308', 24.0, edgeType: 'corridor');
    _addEdge('N021', 'N022', 16.0, edgeType: 'corridor');

    // Building B Auditorium stairs
    _addEdge('N030', 'N060', 30.0, edgeType: 'stairs');
  }

  void _addEdge(
    String from,
    String to,
    double distance, {
    String edgeType = 'corridor',
    bool isAccessible = true,
  }) {
    _edges.add(
      NavigationEdge(
        from: from,
        to: to,
        distance: distance,
        edgeType: edgeType,
        isAccessible: isAccessible,
      ),
    );
    // Add reverse for two-way paths
    _edges.add(
      NavigationEdge(
        from: to,
        to: from,
        distance: distance,
        edgeType: edgeType,
        isAccessible: isAccessible,
      ),
    );
  }

  static const Map<String, String> nodeAliases = {
    // --- Ground Floor Aliases ---
    'el-101': 'N_EL_101',
    'el101': 'N_EL_101',
    'power electronics': 'N_EL_101',
    'power electronics & drives lab': 'N_EL_101',
    'drives lab': 'N_EL_101',
    'el-102': 'N_EL_102',
    'el102': 'N_EL_102',
    'electrical measurement & control lab': 'N_EL_102',
    'electrical measurement': 'N_EL_102',
    'control lab': 'N_EL_102',
    'el-103': 'N_EL_103',
    'el103': 'N_EL_103',
    'one room': 'N_EL_103',
    'el-104': 'N_EL_104',
    'el104': 'N_EL_104',
    'switch gear & protection lab': 'N_EL_104',
    'switchgear & protection lab': 'N_EL_104',
    'switchgear': 'N_EL_104',
    'el-105': 'N_EL_105',
    'el105': 'N_EL_105',
    'analong & digital circuit lab': 'N_EL_105',
    'analog & digital circuit lab': 'N_EL_105',
    'analog circuit lab': 'N_EL_105',
    'digital circuit lab': 'N_EL_105',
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
    'faculty room ground': 'N_FAC_GF',
    'el- 110': 'N_EL_110',
    'el-110': 'N_EL_110',
    'el110': 'N_EL_110',
    'electrical machines. -i lab': 'N_EL_110',
    'electrical machines - i lab': 'N_EL_110',
    'el - 111': 'N_EL_111',
    'el-111': 'N_EL_111',
    'el111': 'N_EL_111',
    '-electrical machines ii lab': 'N_EL_111',
    'electrical machines ii lab': 'N_EL_111',

    // --- First Floor Aliases ---
    'ai-201': 'N_AI_201',
    'ai201': 'N_AI_201',
    'machine learning lab.': 'N_AI_201',
    'machine learning lab': 'N_AI_201',
    'ml lab': 'N_AI_201',
    'ai-202': 'N_AI_202',
    'ai202': 'N_AI_202',
    'deep leaming lab.': 'N_AI_202',
    'deep learning lab': 'N_AI_202',
    'dl lab': 'N_AI_202',
    'cse-203': 'N_CSE_203',
    'cse203': 'N_CSE_203',
    'classroom 8': 'N_CSE_203',
    'ent-205': 'N_ENT_205',
    'ent205': 'N_ENT_205',
    'classroom -2': 'N_ENT_205',
    'classroom 2': 'N_ENT_205',
    'el-206': 'N_EL_206',
    'el206': 'N_EL_206',
    'classroom-6': 'N_EL_206',
    'classroom 6': 'N_EL_206',
    'el-207': 'N_EL_207',
    'el207': 'N_EL_207',
    'hod electrical engg': 'N_EL_207',
    'hod electrical': 'N_EL_207',
    'classroom-7': 'N_CR_208',
    'classroom 7': 'N_CR_208',
    'cr-208': 'N_CR_208',
    'ai-209': 'N_AI_209',
    'ai209': 'N_AI_209',
    'artificial intelligence lab': 'N_AI_209',
    'ai lab': 'N_AI_209',
    'ai-210': 'N_AI_210',
    'ai210': 'N_AI_210',
    'data science lab': 'N_AI_210',
    'ds lab': 'N_AI_210',

    // --- Second Floor Aliases ---
    'ai-311': 'N_AI_311',
    'ai311': 'N_AI_311',
    'classroom-3': 'N_AI_311',
    'classroom 3': 'N_AI_311',
    'ai-301': 'N_AI_301',
    'ai301': 'N_AI_301',
    'project lab': 'N_AI_301',
    'cse-302 (c)': 'N_CSE_302',
    'cse-302': 'N_CSE_302',
    'cse302': 'N_CSE_302',
    'classroom-5': 'N_CSE_302',
    'classroom 5': 'N_CSE_302',
    'ai-303': 'N_AI_303',
    'ai303': 'N_AI_303',
    'faculty: room': 'N_AI_303',
    'cse-304 (c)': 'N_CSE_304',
    'cse-304': 'N_CSE_304',
    'cse304': 'N_CSE_304',
    'cse-305': 'N_CSE_305',
    'cse305': 'N_CSE_305',
    'al -309': 'N_AL_309',
    'al-309': 'N_AL_309',
    'al309': 'N_AL_309',
    'ai 310': 'N_AI_310',
    'ai-310': 'N_AI_310',
    'ai310': 'N_AI_310',
    'programming lab': 'N_AI_310',
    'cse & ai -306/306a- internet of things lab': 'N_CSE_AI_306',
    'cse & ai -306/306a': 'N_CSE_AI_306',
    'internet of things lab': 'N_CSE_AI_306',
    'iot lab': 'N_CSE_AI_306',
    'department office.': 'N_DEPT_OFFICE',
    'department office': 'N_DEPT_OFFICE',
    'dept office': 'N_DEPT_OFFICE',
    'ai-307-classroom -1': 'N_AI_307',
    'ai-307': 'N_AI_307',
    'ai307': 'N_AI_307',
    'classroom -1': 'N_AI_307',
    'classroom 1': 'N_AI_307',
    'ai-308-hod cabir': 'N_AI_308',
    'ai-308': 'N_AI_308',
    'ai308': 'N_AI_308',
    'hod cabir': 'N_AI_308',
    'hod cabin': 'N_AI_308',

    // Landmarks & Legacy
    'main_gate': 'N001',
    'canteen': 'N040',
    'admin': 'N050',
    'administration': 'N050',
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

  NavigationNode? findNode(String id) {
    if (_nodes.containsKey(id)) return _nodes[id];
    final clean = id.trim().toLowerCase();
    final mapped = nodeAliases[clean];
    if (mapped != null && _nodes.containsKey(mapped)) {
      return _nodes[mapped];
    }
    // Case-insensitive fallback
    for (final key in _nodes.keys) {
      if (key.toLowerCase() == clean) return _nodes[key];
    }
    return null;
  }

  /// Full A* Pathfinding Algorithm (Section 10)
  NavigationRoute calculateRoute({
    required String startNodeId,
    required String destinationNodeId,
    String? startLabel,
    String? destinationLabel,
  }) {
    final start = findNode(startNodeId) ?? _nodes['N001']!;
    final goal = findNode(destinationNodeId) ?? _nodes['N013']!;

    final actualStartLabel = startLabel ?? start.name;
    final actualDestLabel = destinationLabel ?? goal.name;

    // Check if start and goal are the same
    if (start.id == goal.id) {
      return NavigationRoute(
        startNodeId: start.id,
        destinationNodeId: goal.id,
        startLabel: actualStartLabel,
        destinationLabel: actualDestLabel,
        distance: 0.0,
        estimatedMinutes: 0,
        floors: [start.floor],
        nodeIds: [start.id],
        nodes: [start],
        instructions: ['You are currently at $actualDestLabel.'],
      );
    }

    // A* Priority Queue tracking
    final openSet = <String>{start.id};
    final cameFrom = <String, String>{};

    final gScore = <String, double>{start.id: 0.0};
    final fScore = <String, double>{start.id: _heuristic(start, goal)};

    while (openSet.isNotEmpty) {
      // Find node in openSet with lowest fScore
      String current = openSet.first;
      double lowestF = fScore[current] ?? double.infinity;
      for (final n in openSet) {
        final f = fScore[n] ?? double.infinity;
        if (f < lowestF) {
          lowestF = f;
          current = n;
        }
      }

      if (current == goal.id) {
        // Reconstruct path
        return _reconstructRoute(
          cameFrom: cameFrom,
          currentId: current,
          start: start,
          goal: goal,
          startLabel: actualStartLabel,
          destLabel: actualDestLabel,
        );
      }

      openSet.remove(current);

      final currentNode = _nodes[current];
      if (currentNode == null) continue;

      // Inspect neighbors
      final outgoingEdges = _edges.where((e) => e.from == current);
      for (final edge in outgoingEdges) {
        final neighbor = edge.to;
        final neighborNode = _nodes[neighbor];
        if (neighborNode == null) continue;

        final tentativeG = (gScore[current] ?? double.infinity) + edge.distance;

        if (tentativeG < (gScore[neighbor] ?? double.infinity)) {
          cameFrom[neighbor] = current;
          gScore[neighbor] = tentativeG;
          fScore[neighbor] = tentativeG + _heuristic(neighborNode, goal);
          openSet.add(neighbor);
        }
      }
    }

    // Direct fallback if disjoint graph segment
    return _buildFallbackRoute(
      start: start,
      goal: goal,
      startLabel: actualStartLabel,
      destLabel: actualDestLabel,
    );
  }

  double _heuristic(NavigationNode a, NavigationNode b) {
    // 3D Euclidean distance with elevation penalty for floor differences
    final dx = a.x - b.x;
    final dz = a.z - b.z;
    final dy = (a.floor - b.floor) * 4.5; // ~4.5m height per floor
    return math.sqrt(dx * dx + dz * dz + dy * dy);
  }

  NavigationRoute _reconstructRoute({
    required Map<String, String> cameFrom,
    required String currentId,
    required NavigationNode start,
    required NavigationNode goal,
    required String startLabel,
    required String destLabel,
  }) {
    final pathIds = <String>[currentId];
    var curr = currentId;
    while (cameFrom.containsKey(curr)) {
      curr = cameFrom[curr]!;
      pathIds.insert(0, curr);
    }

    final pathNodes = pathIds.map((id) => _nodes[id] ?? start).toList();

    // Compute exact distance
    double totalDistance = 0.0;
    for (int i = 0; i < pathIds.length - 1; i++) {
      final from = pathIds[i];
      final to = pathIds[i + 1];
      final edge = _edges.firstWhere(
        (e) => e.from == from && e.to == to,
        orElse: () => NavigationEdge(from: from, to: to, distance: 10.0),
      );
      totalDistance += edge.distance;
    }

    // Walking speed ~1.3 m/s (78 meters per minute) + 30s floor stairs penalty
    final floorsSet = pathNodes.map((n) => n.floor).toSet().toList()..sort();
    final floorChangeCount = (floorsSet.length > 1) ? floorsSet.length - 1 : 0;
    final walkingMinutes = math.max(1, (totalDistance / 75.0).ceil() + (floorChangeCount * 0.5).ceil());

    // Generate natural language step-by-step navigation instructions
    final instructions = <String>[];
    instructions.add('Start at $startLabel.');

    int previousFloor = start.floor;
    for (int i = 1; i < pathNodes.length; i++) {
      final node = pathNodes[i];
      if (node.floor != previousFloor) {
        instructions.add('Take stairs/elevator to Floor ${node.floor}.');
        previousFloor = node.floor;
      } else if (node.isEntrance) {
        instructions.add('Proceed through ${node.name}.');
      }
    }
    instructions.add('Arrive at $destLabel.');

    return NavigationRoute(
      startNodeId: start.id,
      destinationNodeId: goal.id,
      startLabel: startLabel,
      destinationLabel: destLabel,
      distance: totalDistance,
      estimatedMinutes: walkingMinutes,
      floors: floorsSet,
      nodeIds: pathIds,
      nodes: pathNodes,
      building: goal.building,
      instructions: instructions,
    );
  }

  NavigationRoute _buildFallbackRoute({
    required NavigationNode start,
    required NavigationNode goal,
    required String startLabel,
    required String destLabel,
  }) {
    final directDistance = _heuristic(start, goal) * 1.3;
    final floors = {start.floor, goal.floor}.toList()..sort();
    final minutes = math.max(1, (directDistance / 75.0).ceil());

    return NavigationRoute(
      startNodeId: start.id,
      destinationNodeId: goal.id,
      startLabel: startLabel,
      destinationLabel: destLabel,
      distance: directDistance.roundToDouble(),
      estimatedMinutes: minutes,
      floors: floors,
      nodeIds: [start.id, goal.id],
      nodes: [start, goal],
      building: goal.building,
      instructions: [
        'Start at $startLabel.',
        'Proceed toward ${goal.building}, Floor ${goal.floor}.',
        'Arrive at $destLabel.',
      ],
    );
  }
}
