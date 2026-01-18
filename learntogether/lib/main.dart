import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:learntogether/app.dart';
import 'package:learntogether/services/notification_service.dart';
import 'package:learntogether/firebase_options.dart';

void main() async {
  try {
    // Ensure Flutter is initialized before running the app
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize Firebase
    debugPrint("Initializing Firebase...");
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint("Firebase initialized.");

    // Initialize notifications (non-blocking)
    debugPrint("Initializing Notifications...");
    NotificationService.init()
        .then((_) {
          debugPrint("Notifications initialized.");
        })
        .catchError((e) {
          debugPrint("Notification initialization failed: $e");
        });
  } catch (e) {
    debugPrint("Initialization error: $e");
  }

  // Run the app
  debugPrint("Starting app...");
  runApp(const App());
}
                     