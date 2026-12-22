class NavigationEdge {
  const NavigationEdge({
    required this.from,
    required this.to,
    required this.distance,
    this.isAccessible = true,
    this.edgeType = 'corridor',
  });

  final String from;
  final String to;
  final double distance;
  final bool isAccessible;
  final String edgeType; // corridor, stairs, elevator, path, outdoor

  factory NavigationEdge.fromMap(Map<String, dynamic> map) {
    return NavigationEdge(
      from: map['from'] as String? ?? '',
      to: map['to'] as String? ?? '',
      distance: (map['distance'] as num?)?.toDouble() ?? 1.0,
      isAccessible: map['is_accessible'] as bool? ?? true,
      edgeType: map['edge_type'] as String? ?? 'corridor',
    );
  }

  Map<String, dynamic> toMap() => {
        'from': from,
        'to': to,
        'distance': distance,
        'is_accessible': isAccessible,
        'edge_type': edgeType,
      };
}
