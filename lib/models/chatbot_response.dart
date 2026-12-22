import 'campus_location.dart';
import 'navigation_route.dart';

enum ChatbotIntent {
  searchLocation,
  navigate,
  locationInfo,
  nearestLocation,
  distance,
  floorInfo,
  buildingInfo,
  generalCampus,
  unknown,
}

class ChatbotResponse {
  const ChatbotResponse({
    required this.intent,
    required this.replyText,
    this.destination,
    this.route,
    this.suggestedActions = const [],
    this.shouldTriggerNavigation = false,
  });

  final ChatbotIntent intent;
  final String replyText;
  final CampusLocation? destination;
  final NavigationRoute? route;
  final List<String> suggestedActions;
  final bool shouldTriggerNavigation;
}
