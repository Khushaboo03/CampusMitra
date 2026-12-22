class CampusLocation {
  const CampusLocation({
    required this.id,
    required this.name,
    required this.category,
    required this.buildingId,
    required this.buildingName,
    required this.floor,
    required this.nodeId,
    this.aliases = const [],
    this.description = '',
  });

  final String id;
  final String name;
  final String category;
  final String buildingId;
  final String buildingName;
  final int floor;
  final String nodeId;
  final List<String> aliases;
  final String description;

  factory CampusLocation.fromMap(Map<String, dynamic> map) {
    return CampusLocation(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      category: map['category'] as String? ?? 'General',
      buildingId: map['building_id'] as String? ?? 'Campus',
      buildingName: map['building_name'] as String? ?? 'Main Campus',
      floor: (map['floor'] as num?)?.toInt() ?? 0,
      nodeId: map['node_id'] as String? ?? '',
      aliases: (map['aliases'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      description: map['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'building_id': buildingId,
        'building_name': buildingName,
        'floor': floor,
        'node_id': nodeId,
        'aliases': aliases,
        'description': description,
      };
}
