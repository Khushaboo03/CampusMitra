import '../models/campus_location.dart';

class LocationResolver {
  LocationResolver({List<CampusLocation>? customLocations}) {
    if (customLocations != null) {
      _locations.addAll(customLocations);
    } else {
      _initDefaultLocations();
    }
  }

  final List<CampusLocation> _locations = [];

  List<CampusLocation> get allLocations => List.unmodifiable(_locations);

  void _initDefaultLocations() {
    _locations.addAll([
      // --- Campus Landmarks ---
      const CampusLocation(
        id: 'MAIN_GATE',
        name: 'Main Campus Entrance Gate',
        category: 'Entrance',
        buildingId: 'OUTDOOR',
        buildingName: 'Campus Grounds',
        floor: 0,
        nodeId: 'N001',
        aliases: ['main gate', 'gate', 'entrance', 'campus gate', 'security'],
        description: 'Primary security checkpoint and entry point into the college campus.',
      ),
      const CampusLocation(
        id: 'LIBRARY',
        name: 'Central Campus Library',
        category: 'Library',
        buildingId: 'BUILDING_B',
        buildingName: 'Building B (Library Block)',
        floor: 0,
        nodeId: 'N030',
        aliases: ['library', 'central library', 'reading room', 'book bank', 'study hall'],
        description: 'Comprehensive college library with academic journals, digital catalog, and reading area.',
      ),
      const CampusLocation(
        id: 'CANTEEN',
        name: 'Campus Cafeteria & Canteen',
        category: 'Canteen',
        buildingId: 'CANTEEN_BLOCK',
        buildingName: 'Canteen Block',
        floor: 0,
        nodeId: 'N040',
        aliases: ['canteen', 'cafeteria', 'food court', 'cafe', 'mess', 'lunch', 'tea', 'snacks'],
        description: 'Central student dining hall serving breakfast, lunch, coffee, and refreshments.',
      ),
      const CampusLocation(
        id: 'ADMINISTRATION',
        name: 'Administrative & Principal Office',
        category: 'Administration',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Academic Block)',
        floor: 0,
        nodeId: 'N050',
        aliases: ['admin', 'administration', 'principal', 'dean', 'office', 'registrar', 'accounts'],
        description: 'Ground floor offices for student admissions, fee verification, and college principal.',
      ),
      const CampusLocation(
        id: 'AUDITORIUM',
        name: 'College Main Auditorium',
        category: 'Auditorium',
        buildingId: 'BUILDING_B',
        buildingName: 'Building B',
        floor: 1,
        nodeId: 'N060',
        aliases: ['auditorium', 'audi', 'seminar hall', 'hall', 'event hall'],
        description: 'Large 500-seat multi-purpose hall for college events and seminars.',
      ),

      // --- Ground Floor Rooms ---
      const CampusLocation(
        id: 'EL-101',
        name: 'EL-101 Power Electronics & Drives Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Ground Floor)',
        floor: 0,
        nodeId: 'N_EL_101',
        aliases: ['el-101', 'el101', 'power electronics', 'power electronics & drives lab', 'drives lab'],
        description: 'Ground floor laboratory for power electronics converters and motor drive experiments.',
      ),
      const CampusLocation(
        id: 'EL-102',
        name: 'EL-102 Electrical Measurement & Control Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Ground Floor)',
        floor: 0,
        nodeId: 'N_EL_102',
        aliases: ['el-102', 'el102', 'electrical measurement', 'control lab', 'measurement lab'],
        description: 'Ground floor laboratory equipped for precision instrumentation and control systems.',
      ),
      const CampusLocation(
        id: 'EL-103',
        name: 'EL-103 One Room',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Ground Floor)',
        floor: 0,
        nodeId: 'N_EL_103',
        aliases: ['el-103', 'el103', 'one room', 'room 103'],
        description: 'Ground floor tutorial room and multipurpose academic space.',
      ),
      const CampusLocation(
        id: 'EL-104',
        name: 'EL-104 Switchgear & Protection Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Ground Floor)',
        floor: 0,
        nodeId: 'N_EL_104',
        aliases: ['el-104', 'el104', 'switch gear', 'switchgear', 'protection lab', 'switchgear & protection'],
        description: 'Ground floor power systems protection testing and relay operation laboratory.',
      ),
      const CampusLocation(
        id: 'EL-105',
        name: 'EL-105 Analog & Digital Circuit Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Ground Floor)',
        floor: 0,
        nodeId: 'N_EL_105',
        aliases: ['el-105', 'el105', 'analog & digital circuit lab', 'analog circuit lab', 'digital circuit lab'],
        description: 'Ground floor electronics laboratory for analog ICs and digital circuit design.',
      ),
      const CampusLocation(
        id: 'EL-106',
        name: 'EL-106 Girls Common Room',
        category: 'Common Room',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Ground Floor)',
        floor: 0,
        nodeId: 'N_EL_106',
        aliases: ['el-106', 'el106', 'girls common room', 'gcr', 'girls room'],
        description: 'Ground floor dedicated recreation and rest lounge for female students.',
      ),
      const CampusLocation(
        id: 'ENT-107',
        name: 'ENT-107 PG Classroom',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Ground Floor)',
        floor: 0,
        nodeId: 'N_ENT_107',
        aliases: ['ent-107', 'ent107', 'pg class room', 'pg classroom', 'pg room'],
        description: 'Ground floor specialized lecture room for postgraduate scholars.',
      ),
      const CampusLocation(
        id: 'EL-108',
        name: 'EL-108 Computational Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Ground Floor)',
        floor: 0,
        nodeId: 'N_EL_108',
        aliases: ['el-108', 'el108', 'computational lab', 'computation lab'],
        description: 'Ground floor computer simulation laboratory for electrical CAD and numerical analysis.',
      ),
      const CampusLocation(
        id: 'FAC-GF',
        name: 'Faculty Room (Ground Floor)',
        category: 'Faculty Office',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Ground Floor)',
        floor: 0,
        nodeId: 'N_FAC_GF',
        aliases: ['faculty room', 'ground floor faculty room', 'faculty cabin', 'teachers room'],
        description: 'Workstations and consultation space for ground floor academic teaching staff.',
      ),
      const CampusLocation(
        id: 'EL-110',
        name: 'EL-110 Electrical Machines - I Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Ground Floor)',
        floor: 0,
        nodeId: 'N_EL_110',
        aliases: ['el-110', 'el110', 'electrical machines -i lab', 'machines 1 lab', 'machines i lab'],
        description: 'Ground floor heavy machinery lab for DC machines and transformers testing.',
      ),
      const CampusLocation(
        id: 'EL-111',
        name: 'EL-111 Electrical Machines - II Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Ground Floor)',
        floor: 0,
        nodeId: 'N_EL_111',
        aliases: ['el-111', 'el111', 'electrical machines ii lab', 'machines 2 lab', 'machines ii lab'],
        description: 'Ground floor synchronous generators and induction motors testing laboratory.',
      ),

      // --- First Floor Rooms ---
      const CampusLocation(
        id: 'AI-201',
        name: 'AI-201 Machine Learning Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (First Floor)',
        floor: 1,
        nodeId: 'N_AI_201',
        aliases: ['ai-201', 'ai201', 'machine learning lab', 'ml lab'],
        description: 'First floor high-performance GPU cluster laboratory for Machine Learning workflows.',
      ),
      const CampusLocation(
        id: 'AI-202',
        name: 'AI-202 Deep Learning Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (First Floor)',
        floor: 1,
        nodeId: 'N_AI_202',
        aliases: ['ai-202', 'ai202', 'deep learning lab', 'dl lab', 'deep leaming lab'],
        description: 'First floor specialized workstation lab for neural network modeling and computer vision.',
      ),
      const CampusLocation(
        id: 'CSE-203',
        name: 'CSE-203 Classroom 8',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (First Floor)',
        floor: 1,
        nodeId: 'N_CSE_203',
        aliases: ['cse-203', 'cse203', 'classroom 8', 'cr 8', 'cr8', 'room 203'],
        description: 'First floor lecture classroom for Computer Science and Engineering students.',
      ),
      const CampusLocation(
        id: 'ENT-205',
        name: 'ENT-205 Classroom - 2',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (First Floor)',
        floor: 1,
        nodeId: 'N_ENT_205',
        aliases: ['ent-205', 'ent205', 'classroom -2', 'classroom 2', 'cr 2'],
        description: 'First floor lecture classroom for Electronics & Telecommunication engineering.',
      ),
      const CampusLocation(
        id: 'EL-206',
        name: 'EL-206 Classroom - 6',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (First Floor)',
        floor: 1,
        nodeId: 'N_EL_206',
        aliases: ['el-206', 'el206', 'classroom-6', 'classroom 6', 'cr 6'],
        description: 'First floor lecture room for Electrical Engineering degree courses.',
      ),
      const CampusLocation(
        id: 'EL-207',
        name: 'EL-207 HOD Electrical Engg',
        category: 'Faculty Office',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (First Floor)',
        floor: 1,
        nodeId: 'N_EL_207',
        aliases: ['el-207', 'el207', 'hod electrical', 'hod electrical engg', 'electrical hod'],
        description: 'First floor executive office and cabin of the Head of Department, Electrical Engineering.',
      ),
      const CampusLocation(
        id: 'CR-208',
        name: 'Classroom - 7 (CR-208)',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (First Floor)',
        floor: 1,
        nodeId: 'N_CR_208',
        aliases: ['classroom-7', 'classroom 7', 'cr-7', 'cr 7', 'cr-208'],
        description: 'First floor lecture classroom equipped with digital smart board.',
      ),
      const CampusLocation(
        id: 'AI-209',
        name: 'AI-209 Artificial Intelligence Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (First Floor)',
        floor: 1,
        nodeId: 'N_AI_209',
        aliases: ['ai-209', 'ai209', 'artificial intelligence lab', 'ai lab'],
        description: 'First floor advanced computing lab for applied AI and robotics development.',
      ),
      const CampusLocation(
        id: 'AI-210',
        name: 'AI-210 Data Science Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (First Floor)',
        floor: 1,
        nodeId: 'N_AI_210',
        aliases: ['ai-210', 'ai210', 'data science lab', 'ds lab'],
        description: 'First floor data analytics and big data processing computing laboratory.',
      ),

      // --- Second Floor Rooms ---
      const CampusLocation(
        id: 'AI-311',
        name: 'AI-311 Classroom - 3',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Second Floor)',
        floor: 2,
        nodeId: 'N_AI_311',
        aliases: ['ai-311', 'ai311', 'classroom-3', 'classroom 3', 'cr 3'],
        description: 'Second floor classroom for Artificial Intelligence & Data Science degree batch.',
      ),
      const CampusLocation(
        id: 'AI-301',
        name: 'AI-301 Project Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Second Floor)',
        floor: 2,
        nodeId: 'N_AI_301',
        aliases: ['ai-301', 'ai301', 'project lab', 'ai project lab', 'capstone lab'],
        description: 'Second floor capstone research and senior student project development lab.',
      ),
      const CampusLocation(
        id: 'CSE-302',
        name: 'CSE-302 (C) Classroom - 5',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Second Floor)',
        floor: 2,
        nodeId: 'N_CSE_302',
        aliases: ['cse-302', 'cse302', 'cse-302 (c)', 'classroom-5', 'classroom 5', 'cr 5'],
        description: 'Second floor lecture classroom with modern AV facilities.',
      ),
      const CampusLocation(
        id: 'AI-303',
        name: 'AI-303 Faculty Room',
        category: 'Faculty Office',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Second Floor)',
        floor: 2,
        nodeId: 'N_AI_303',
        aliases: ['ai-303', 'ai303', 'faculty room', 'ai faculty room', 'staff room 303'],
        description: 'Second floor workstations and cabins for AI & Data Science faculty members.',
      ),
      const CampusLocation(
        id: 'CSE-304',
        name: 'CSE-304 (C) Classroom - 6',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Second Floor)',
        floor: 2,
        nodeId: 'N_CSE_304',
        aliases: ['cse-304', 'cse304', 'cse-304 (c)', 'classroom-6', 'classroom 6'],
        description: 'Second floor lecture classroom for computer engineering students.',
      ),
      const CampusLocation(
        id: 'CSE-305',
        name: 'CSE-305 Classroom - 7',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Second Floor)',
        floor: 2,
        nodeId: 'N_CSE_305',
        aliases: ['cse-305', 'cse305', 'classroom-7', 'classroom 7', 'cr 7'],
        description: 'Second floor spacious classroom designed for technical lectures and seminars.',
      ),
      const CampusLocation(
        id: 'AL-309',
        name: 'AL-309 Classroom - 2',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Second Floor)',
        floor: 2,
        nodeId: 'N_AL_309',
        aliases: ['al -309', 'al-309', 'al309', 'ai-309', 'ai309', 'classroom- 2', 'classroom 2'],
        description: 'Second floor modern classroom for core curriculum subjects.',
      ),
      const CampusLocation(
        id: 'AI-310',
        name: 'AI-310 Programming Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Second Floor)',
        floor: 2,
        nodeId: 'N_AI_310',
        aliases: ['ai 310', 'ai-310', 'ai310', 'programming lab', 'coding lab'],
        description: 'Second floor hands-on software development and programming lab.',
      ),
      const CampusLocation(
        id: 'CSE-AI-306',
        name: 'CSE & AI - 306/306A Internet of Things Lab',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Second Floor)',
        floor: 2,
        nodeId: 'N_CSE_AI_306',
        aliases: [
          'cse & ai -306/306a',
          'internet of things lab',
          'iot lab',
          '306/306a',
          'cse-ai-306'
        ],
        description: 'Second floor embedded systems, sensor networks, and IoT hardware laboratory.',
      ),
      const CampusLocation(
        id: 'DEPT-OFFICE',
        name: 'Department Office',
        category: 'Administration',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Second Floor)',
        floor: 2,
        nodeId: 'N_DEPT_OFFICE',
        aliases: ['department office', 'dept office', 'hod office', 'admin office floor 2'],
        description: 'Second floor central departmental administrative and student inquiries office.',
      ),
      const CampusLocation(
        id: 'AI-307',
        name: 'AI-307 Classroom - 1',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Second Floor)',
        floor: 2,
        nodeId: 'N_AI_307',
        aliases: ['ai-307', 'ai307', 'classroom -1', 'classroom 1', 'cr 1'],
        description: 'Second floor lecture classroom for artificial intelligence coursework.',
      ),
      const CampusLocation(
        id: 'AI-308',
        name: 'AI-308 HOD Cabin',
        category: 'Faculty Office',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Second Floor)',
        floor: 2,
        nodeId: 'N_AI_308',
        aliases: ['ai-308', 'ai308', 'hod cabir', 'hod cabin', 'hod ai', 'hod cabin ai'],
        description: 'Second floor executive cabin of the Head of Department, AI & Data Science.',
      ),

      // --- Backward-compatibility Locations ---
      const CampusLocation(
        id: 'COMPUTER_LAB',
        name: 'Computer Laboratory 1',
        category: 'Laboratory',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Academic Block)',
        floor: 1,
        nodeId: 'N_EL_108',
        aliases: ['computer lab', 'computer laboratory', 'cs lab', 'cs-lab-1'],
        description: 'Computing laboratory equipped for technical coursework.',
      ),
      const CampusLocation(
        id: 'CS_101',
        name: 'Classroom 101 (CS-101)',
        category: 'Classroom',
        buildingId: 'BUILDING_A',
        buildingName: 'Building A (Academic Block)',
        floor: 1,
        nodeId: 'N_CSE_203',
        aliases: ['room 101', 'cs-101', '101', 'classroom 101'],
        description: 'Lecture room for engineering tutorials.',
      ),
    ]);
  }

  CampusLocation? resolve(String query) {
    final clean = _normalize(query);
    if (clean.isEmpty) return null;

    // Exact ID match
    for (final loc in _locations) {
      if (loc.id.toLowerCase() == clean) return loc;
    }

    // Exact name match
    for (final loc in _locations) {
      if (loc.name.toLowerCase() == clean) return loc;
    }

    // Aliases exact match
    for (final loc in _locations) {
      for (final a in loc.aliases) {
        if (a.toLowerCase() == clean) return loc;
      }
    }

    // Substring match in aliases
    for (final loc in _locations) {
      for (final a in loc.aliases) {
        if (clean.contains(a.toLowerCase()) || a.toLowerCase().contains(clean)) {
          return loc;
        }
      }
    }

    // Substring in name
    for (final loc in _locations) {
      if (loc.name.toLowerCase().contains(clean) || clean.contains(loc.name.toLowerCase())) {
        return loc;
      }
    }

    // Keyword tokens match
    final words = clean.split(RegExp(r'\s+')).where((w) => w.length > 2).toList();
    for (final word in words) {
      for (final loc in _locations) {
        if (loc.name.toLowerCase().contains(word)) return loc;
        for (final a in loc.aliases) {
          if (a.toLowerCase().contains(word)) return loc;
        }
      }
    }

    return null;
  }

  List<CampusLocation> autocomplete(String query) {
    final clean = _normalize(query);
    if (clean.isEmpty) return _locations.take(6).toList();

    return _locations.where((loc) {
      if (loc.name.toLowerCase().contains(clean)) return true;
      if (loc.id.toLowerCase().contains(clean)) return true;
      if (loc.buildingName.toLowerCase().contains(clean)) return true;
      for (final a in loc.aliases) {
        if (a.toLowerCase().contains(clean)) return true;
      }
      return false;
    }).toList();
  }

  String _normalize(String input) {
    var text = input.trim().toLowerCase();
    text = text.replaceAll(RegExp(r'[?!.,;:]'), '');
    text = text.replaceAll(
      RegExp(
        r'^(where\s+is|how\s+do\s+i\s+get\s+to|how\s+do\s+i\s+reach|take\s+me\s+to|navigate\s+to|find\s+me|show\s+me\s+route\s+to|show\s+me|find|direction\s+to|the)\s+',
      ),
      '',
    );
    return text.trim();
  }
}
