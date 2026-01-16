import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:learntogether/providers/auth_provider.dart';
import 'package:learntogether/screens/auth/auth_screen.dart';
import 'package:learntogether/screens/home/home_screen.dart';
import 'package:learntogether/screens/intro/splash_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return StreamBuilder<User?>(
      stream: authProvider.authStateChanges,
      builder: (context, snapshot) {
        // If connection is active, decide which screen to show
        if (snapshot.connectionState == ConnectionState.active) {
          User? user = snapshot.data;

          if (user == null) {
            return const AuthScreen();
          } else {
            return const HomeScreen();
          }
        }

        // Otherwise show splash while waiting for connection
        return const SplashScreen();
      },
    );
  }
}
