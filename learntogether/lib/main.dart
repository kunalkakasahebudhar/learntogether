import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:learntogether/app.dart';
import 'package:learntogether/services/notification_service.dart';
import 'package:learntogether/firebase_options.dart';

void main() async {
  // Ensure Flutter is initialized before running the app
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize notifications
  await NotificationService.init();

  // Run the app with error handling
  runApp(const App());
}
                     