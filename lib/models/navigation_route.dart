import 'navigation_node.dart';

class NavigationRoute {
  const NavigationRoute({
    required this.startNodeId,
    required this.destinationNodeId,
    required this.startLabel,
    required this.destinationLabel,
    required this.distance,
    required this.estimatedMinutes,
    required this.floors,
    required this.nodeIds,
    this.nodes = const [],
    this.building = 'Campus',
    this.instructions = const [],
    this.isAccessible = true,
  });

  final String startNodeId;
  final String destinationNodeId;
  final String startLabel;
  final String destinationLabel;
  final double distance;
  final int estimatedMinutes;
  final List<int> floors;
  final List<String> nodeIds;
  final List<NavigationNode> nodes;
  final String building;
  final List<String> instructions;
  final bool isAccessible;

  factory NavigationRoute.fromMap(Map<String, dynamic> map) {
    return NavigationRoute(
      startNodeId: map['start'] as String? ?? '',
      destinationNodeId: map['destination'] as String? ?? '',
      startLabel: map['start_label'] as String? ?? '',
      destinationLabel: map['destination_label'] as String? ?? '',
      distance: (map['distance'] as num?)?.toDouble() ?? 0.0,
      estimatedMinutes: (map['estimatedMinutes'] as num?)?.toInt() ?? 1,
      floors: (map['floors'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList() ?? [0],
      nodeIds: (map['nodes'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      building: map['building'] as String? ?? 'Campus',
      instructions: (map['instructions'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isAccessible: map['is_accessible'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'start': startNodeId,
        'destination': destinationNodeId,
        'start_label': startLabel,
        'destination_label': destinationLabel,
        'distance': distance,
        'estimatedMinutes': estimatedMinutes,
        'floors': floors,
        'nodes': nodeIds,
        'building': building,
        'instructions': instructions,
        'is_accessible': isAccessible,
      };
}
