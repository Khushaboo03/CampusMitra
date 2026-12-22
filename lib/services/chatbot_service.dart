import '../models/chatbot_response.dart';
import 'location_resolver.dart';
import 'routing_service.dart';

abstract class ChatbotService {
  Future<ChatbotResponse> sendMessage(String message, {String? startNodeId});
}

class LocalChatbotService implements ChatbotService {
  LocalChatbotService({
    LocationResolver? locationResolver,
    RoutingService? routingService,
  })  : _locationResolver = locationResolver ?? LocationResolver(),
        _routingService = routingService ?? RoutingService();

  final LocationResolver _locationResolver;
  final RoutingService _routingService;

  @override
  Future<ChatbotResponse> sendMessage(String message, {String? startNodeId}) async {
    final query = message.trim();
    if (query.isEmpty) {
      return const ChatbotResponse(
        intent: ChatbotIntent.unknown,
        replyText: 'Please ask a campus navigation question, for example: “How do I get to the Computer Lab?” or “Where is the library?”.',
        suggestedActions: ['Find Library', 'Find Computer Lab', 'Nearest Canteen'],
      );
    }

    final lower = query.toLowerCase();

    // 1. General greetings / help
    if (lower == 'hi' || lower == 'hello' || lower == 'hey' || lower.contains('help')) {
      return const ChatbotResponse(
        intent: ChatbotIntent.generalCampus,
        replyText:
            'Hi! I’m your Smart Campus Navigation Assistant.\n\nI can help you find classrooms, labs, offices, and calculate 3D walking routes across campus.\n\nTry asking:\n• “How do I get to the Computer Lab?”\n• “Where is the library?”\n• “Which floor is Room 101?”',
        suggestedActions: [
          'Find Library',
          'Find Computer Lab',
          'Nearest Canteen',
          'Navigate to Admin',
        ],
      );
    }

    // 2. Classify intent
    final intent = _detectIntent(lower);
    final destination = _locationResolver.resolve(query);

    if (destination == null) {
      return ChatbotResponse(
        intent: ChatbotIntent.unknown,
        replyText:
            'I couldn\'t find that location on the campus map.\n\nTry searching for:\n• Library\n• Computer Lab 1\n• Room 101 (CS-101)\n• Administration\n• Cafeteria / Canteen',
        suggestedActions: [
          'Find Library',
          'Find Computer Lab',
          'Find Room 101',
          'Nearest Canteen',
        ],
      );
    }

    // 3. Navigation intent -> Calculate A* route (Section 18 & 19)
    if (intent == ChatbotIntent.navigate) {
      final actualStart = startNodeId ?? 'N001';
      final route = _routingService.calculateRoute(
        startNodeId: actualStart,
        destinationNodeId: destination.nodeId,
        destinationLabel: destination.name,
      );

      final reply =
          'I\'ve found ${destination.name}.\n\nIt is in ${destination.buildingName}, Floor ${destination.floor}.\n\nIt is approximately ${route.distance.toInt()} meters away and will take around ${route.estimatedMinutes} minute${route.estimatedMinutes == 1 ? "" : "s"}.\n\nStart 3D navigation?';

      return ChatbotResponse(
        intent: ChatbotIntent.navigate,
        replyText: reply,
        destination: destination,
        route: route,
        shouldTriggerNavigation: true,
        suggestedActions: ['Open 3D Route', 'Alternative Route', 'Cancel'],
      );
    }

    // 4. Floor Info intent
    if (intent == ChatbotIntent.floorInfo) {
      return ChatbotResponse(
        intent: ChatbotIntent.floorInfo,
        replyText:
            '${destination.name} is on Floor ${destination.floor} of ${destination.buildingName}. Would you like directions?',
        destination: destination,
        suggestedActions: ['Take me there', 'Show on map'],
      );
    }

    // 5. Building Info intent
    if (intent == ChatbotIntent.buildingInfo) {
      return ChatbotResponse(
        intent: ChatbotIntent.buildingInfo,
        replyText:
            '${destination.name} is located in ${destination.buildingName} (Floor ${destination.floor}).',
        destination: destination,
        suggestedActions: ['Navigate here', 'Show on map'],
      );
    }

    // 6. Distance / ETA intent
    if (intent == ChatbotIntent.distance) {
      final actualStart = startNodeId ?? 'N001';
      final route = _routingService.calculateRoute(
        startNodeId: actualStart,
        destinationNodeId: destination.nodeId,
      );

      return ChatbotResponse(
        intent: ChatbotIntent.distance,
        replyText:
            '${destination.name} is about ${route.distance.toInt()} meters away (~${route.estimatedMinutes} min walking time from your position).',
        destination: destination,
        route: route,
        suggestedActions: ['Start Navigation', 'Cancel'],
      );
    }

    // 7. Search / Location info default
    return ChatbotResponse(
      intent: ChatbotIntent.searchLocation,
      replyText:
          '${destination.name} is located in ${destination.buildingName}, Floor ${destination.floor}.\n\n${destination.description}\n\nWould you like walking directions?',
      destination: destination,
      suggestedActions: ['Yes, Navigate', 'View on Map'],
    );
  }

  ChatbotIntent _detectIntent(String lower) {
    if (lower.contains('take me') ||
        lower.contains('how do i get') ||
        lower.contains('how do i reach') ||
        lower.contains('navigate to') ||
        lower.contains('show me the route') ||
        lower.contains('directions to') ||
        lower.contains('route to') ||
        lower.contains('go to')) {
      return ChatbotIntent.navigate;
    }

    if (lower.contains('which floor') || lower.contains('what floor')) {
      return ChatbotIntent.floorInfo;
    }

    if (lower.contains('which building') || lower.contains('what building')) {
      return ChatbotIntent.buildingInfo;
    }

    if (lower.contains('how far') ||
        lower.contains('how long will it take') ||
        lower.contains('distance') ||
        lower.contains('walking time')) {
      return ChatbotIntent.distance;
    }

    if (lower.contains('nearest') || lower.contains('closest')) {
      return ChatbotIntent.nearestLocation;
    }

    if (lower.contains('where is') || lower.contains('find')) {
      return ChatbotIntent.searchLocation;
    }

    return ChatbotIntent.searchLocation;
  }
}
