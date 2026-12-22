class NavigationNode {
  const NavigationNode({
    required this.id,
    required this.name,
    required this.building,
    required this.floor,
    required this.x,
    required this.y,
    required this.z,
    this.isEntrance = false,
    this.isStairs = false,
    this.isElevator = false,
  });

  final String id;
  final String name;
  final String building;
  final int floor;
  final double x;
  final double y;
  final double z;
  final bool isEntrance;
  final bool isStairs;
  final bool isElevator;

  factory NavigationNode.fromMap(Map<String, dynamic> map) {
    final pos = map['position'] as Map<String, dynamic>?;
    return NavigationNode(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      building: map['building'] as String? ?? '',
      floor: (map['floor'] as num?)?.toInt() ?? 0,
      x: (pos?['x'] as num?)?.toDouble() ?? (map['x'] as num?)?.toDouble() ?? 0.0,
      y: (pos?['y'] as num?)?.toDouble() ?? (map['y'] as num?)?.toDouble() ?? 0.0,
      z: (pos?['z'] as num?)?.toDouble() ?? (map['z'] as num?)?.toDouble() ?? 0.0,
      isEntrance: map['is_entrance'] as bool? ?? false,
      isStairs: map['is_stairs'] as bool? ?? false,
      isElevator: map['is_elevator'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'building': building,
        'floor': floor,
        'position': {'x': x, 'y': y, 'z': z},
        'x': x,
        'y': y,
        'z': z,
        'is_entrance': isEntrance,
        'is_stairs': isStairs,
        'is_elevator': isElevator,
      };
}
