import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/connectivity_service.dart';
import 'services/firestore_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseReady = false;
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    firebaseReady = true;
  } catch (e) {
    debugPrint('Firebase startup notice: running with resilient embedded demo data ($e)');
    firebaseReady = false;
  }

  final firestore = FirestoreService(isLive: firebaseReady);
  final auth = AuthService(firestoreService: firestore, isLive: firebaseReady);
  final connectivity = ConnectivityService();

  runApp(
    CampusNavigatorApp(
      firestoreService: firestore,
      authService: auth,
      connectivityService: connectivity,
    ),
  );
}

class BootstrapErrorApp extends StatelessWidget {
  const BootstrapErrorApp({super.key, required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Text('$title\n\n$message', textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}

