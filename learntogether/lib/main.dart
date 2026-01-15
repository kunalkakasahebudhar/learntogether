import 'package:flutter/material.dart';
import 'package:learntogether/app.dart';
import 'package:learntogether/services/notification_service.dart';

void main() async {
  // Ensure Flutter is initialized before running the app
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notifications
  await NotificationService.init();

  // Run the app with error handling
  runApp(const App());
}
                     