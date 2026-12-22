import 'package:flutter/foundation.dart';
import '../models/campus_location.dart';
import '../models/navigation_route.dart';
import '../services/routing_service.dart';

enum NavigationState {
  idle,
  preparing,
  active,
  arrived,
  failed,
}

class NavigationController extends ChangeNotifier {
  NavigationController({RoutingService? routingService})
      : _routingService = routingService ?? RoutingService();

  final RoutingService _routingService;

  // Existing properties preserved for 100% backward-compatibility
  String? startNode = 'N001';
  String? startLabel = 'Main Campus Entrance Gate';
  String? destNode;
  String? destLabel;

  // Enhanced state management (Section 28 & 29)
  NavigationState navigationState = NavigationState.idle;
  NavigationRoute? currentRoute;
  CampusLocation? selectedLocation;
  int currentFloor = 1;
  bool isPresentationMode = false;

  bool get hasStartNode => startNode != null && startNode!.isNotEmpty;
  bool get hasDestination => destNode != null && destNode!.isNotEmpty;
  double get distance => currentRoute?.distance ?? 0.0;
  int get estimatedMinutes => currentRoute?.estimatedMinutes ?? 0;

  void setStart({required String nodeId, required String label}) {
    startNode = nodeId;
    startLabel = label;
    if (hasDestination) {
      _recalculateCurrentRoute();
    }
    notifyListeners();
  }

  void setDestination({
    required String nodeId,
    String? label,
    CampusLocation? location,
  }) {
    destNode = nodeId;
    destLabel = label ?? location?.name ?? nodeId;
    selectedLocation = location;
    _recalculateCurrentRoute();
    notifyListeners();
  }

  void prepareRoute({
    required String destNodeId,
    String? destinationLabel,
    CampusLocation? location,
  }) {
    destNode = destNodeId;
    destLabel = destinationLabel ?? location?.name ?? destNodeId;
    selectedLocation = location;
    _recalculateCurrentRoute();
    notifyListeners();
  }

  void openRoute(NavigationRoute route) {
    startNode = route.startNodeId;
    startLabel = route.startLabel;
    destNode = route.destinationNodeId;
    destLabel = route.destinationLabel;
    currentRoute = route;
    if (route.floors.isNotEmpty) {
      currentFloor = route.floors.first;
    }
    navigationState = NavigationState.preparing;
    notifyListeners();
  }

  void calculateRoute({
    String? startId,
    required String destinationId,
    String? startName,
    String? destinationName,
  }) {
    final actualStart = startId ?? startNode ?? 'N001';
    final actualStartName = startName ?? startLabel ?? 'Current Location';

    final route = _routingService.calculateRoute(
      startNodeId: actualStart,
      destinationNodeId: destinationId,
      startLabel: actualStartName,
      destinationLabel: destinationName,
    );

    openRoute(route);
  }

  void _recalculateCurrentRoute() {
    if (destNode == null) return;
    final actualStart = startNode ?? 'N001';
    final actualStartLabel = startLabel ?? 'Main Campus Gate';

    currentRoute = _routingService.calculateRoute(
      startNodeId: actualStart,
      destinationNodeId: destNode!,
      startLabel: actualStartLabel,
      destinationLabel: destLabel,
    );
  }

  void swapStartAndDestination() {
    if (destNode == null) return;
    final tempNode = startNode;
    final tempLabel = startLabel;

    startNode = destNode;
    startLabel = destLabel;

    destNode = tempNode;
    destLabel = tempLabel;

    _recalculateCurrentRoute();
    notifyListeners();
  }

  void startNavigationSession() {
    navigationState = NavigationState.active;
    notifyListeners();
  }

  void markArrived() {
    navigationState = NavigationState.arrived;
    notifyListeners();
  }

  void setFloor(int floor) {
    currentFloor = floor;
    notifyListeners();
  }

  void togglePresentationMode(bool enabled) {
    isPresentationMode = enabled;
    if (enabled) {
      // Preload standard demo route (Section 31):
      // Main Gate -> Main Building -> First Floor -> Computer Laboratory
      calculateRoute(
        startId: 'N001',
        startName: 'Main Campus Gate',
        destinationId: 'N013',
        destinationName: 'Computer Laboratory 1',
      );
    }
    notifyListeners();
  }

  void clearDestination() {
    destNode = null;
    destLabel = null;
    selectedLocation = null;
    currentRoute = null;
    navigationState = NavigationState.idle;
    notifyListeners();
  }

  void reset() {
    startNode = 'N001';
    startLabel = 'Main Campus Entrance Gate';
    clearDestination();
  }
}
