import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'controllers/connectivity_controller.dart';
import 'controllers/navigation_controller.dart';
import 'controllers/teacher_controller.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/chatbot_intent_engine.dart';
import 'services/chatbot_service.dart';
import 'services/connectivity_service.dart';
import 'services/firestore_service.dart';
import 'services/location_resolver.dart';
import 'services/routing_service.dart';
import 'services/unity_bridge_service.dart';

class CampusNavigatorApp extends StatelessWidget {
  const CampusNavigatorApp({
    super.key,
    required this.firestoreService,
    required this.authService,
    required this.connectivityService,
  });

  final FirestoreService firestoreService;
  final AuthService authService;
  final ConnectivityService connectivityService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FirestoreService>.value(value: firestoreService),
        Provider<AuthService>.value(value: authService),
        Provider<ConnectivityService>.value(value: connectivityService),
        Provider<RoutingService>(create: (_) => RoutingService()),
        Provider<LocationResolver>(create: (_) => LocationResolver()),
        Provider<ChatbotService>(
          create: (ctx) => LocalChatbotService(
            locationResolver: ctx.read<LocationResolver>(),
            routingService: ctx.read<RoutingService>(),
          ),
        ),
        Provider<ChatbotIntentEngine>(
          create: (_) => ChatbotIntentEngine(firestoreService),
        ),
        Provider<UnityBridgeService>(
          create: (_) => UnityBridgeService(),
          dispose: (_, s) => s.dispose(),
        ),
        ChangeNotifierProvider(
          create: (_) => ConnectivityController(connectivityService),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthController(
            authService: authService,
            firestoreService: firestoreService,
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => NavigationController(
            routingService: ctx.read<RoutingService>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TeacherController(firestoreService),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const SplashScreen(),

      ),
    );
  }
}
