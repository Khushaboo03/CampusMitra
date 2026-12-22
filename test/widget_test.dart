import 'package:flutter_test/flutter_test.dart';

import 'package:campus_navigator/core/constants/qr_formats.dart';
import 'package:campus_navigator/services/firestore_service.dart';
import 'package:campus_navigator/services/location_resolver.dart';
import 'package:campus_navigator/services/qr_parser_service.dart';
import 'package:campus_navigator/services/routing_service.dart';

void main() {
  test('parses location and room QR payloads', () {
    final parser = QrParserService();
    final loc = parser.parse('CAMPUS:LOC:CS-ENTRANCE');
    expect(loc.kind, QrKind.location);
    expect(loc.value, 'CS-ENTRANCE');
    expect(QrFormats.isRoomPayload('CAMPUS:ROOM:CS-LAB-1'), isTrue);
    final room = parser.parse('CAMPUS:ROOM:CS-LAB-1');
    expect(room.kind, QrKind.room);
    expect(room.value, 'CS-LAB-1');
  });

  test('rejects malformed QR payloads', () {
    expect(() => QrParserService().parse('HELLO'), throwsA(isA<Exception>()));
  });

  test('resolves floor-wise rooms correctly', () {
    final resolver = LocationResolver();

    // Ground floor
    final el101 = resolver.resolve('EL-101');
    expect(el101, isNotNull);
    expect(el101!.floor, 0);
    expect(el101.name, contains('Power Electronics'));

    // First floor
    final ai201 = resolver.resolve('AI-201');
    expect(ai201, isNotNull);
    expect(ai201!.floor, 1);
    expect(ai201.name, contains('Machine Learning'));

    // Second floor
    final cse306 = resolver.resolve('306');
    expect(cse306, isNotNull);
    expect(cse306!.floor, 2);
    expect(cse306.name, contains('Internet of Things'));
  });

  test('routes between floors using A* pathfinding', () {
    final router = RoutingService();
    // Route from Ground floor EL-101 to Second floor AI-301
    final route = router.calculateRoute(
      startNodeId: 'N_EL_101',
      destinationNodeId: 'N_AI_301',
    );
    expect(route.nodeIds, contains('N_EL_101'));
    expect(route.nodeIds, contains('N004')); // Ground stairs
    expect(route.nodeIds, contains('N010')); // Floor 1 stairs
    expect(route.nodeIds, contains('N020')); // Floor 2 stairs
    expect(route.nodeIds, contains('N_AI_301'));
  });

  test('lists checked-in AI & DS teachers as available in demo data', () async {
    final firestore = FirestoreService(isLive: false);
    final teachers = await firestore.watchTeachers().first;
    final availableTeacherNames = teachers
        .where(
          (teacher) =>
              teacher.department == 'AI & Data Science' &&
              teacher.isAvailableAndSharing,
        )
        .map((teacher) => teacher.name)
        .toSet();

    expect(
      availableTeacherNames,
      containsAll([
        'Dr. M. S. Otari (HOD AI & DS)',
        'Prof. A S Adhatrao',
        'Prof. G N Chanderki',
        'Prof. V. A. Sangolgi',
        'Prof. G N Swami',
        'Prof. S G Sanmukh',
        'Prof. N B Aherwadi',
      ]),
    );
  });
}

