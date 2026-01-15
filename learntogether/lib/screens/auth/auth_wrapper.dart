import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:learntogether/providers/auth_provider.dart';
import 'package:learntogether/providers/settings_provider.dart';
import 'package:learntogether/screens/auth/auth_screen.dart';
import 'package:learntogether/screens/home/home_screen.dart';
import 'package:learntogether/screens/intro/splash_screen.dart';
import 'package:learntogether/screens/intro/onboarding_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, SettingsProvider>(
      builder: (context, authProvider, settingsProvider, child) {
        // Wait for settings to initialize (shared_preferences)
        if (!settingsProvider.isInitialized) {
          return const SplashScreen();
        }

        // 1. Check if it's the first time
        if (settingsProvider.isFirstTime) {
          return const OnboardingScreen();
        }

        // 2. Check Authentication State
        return StreamBuilder<User?>(
          stream: authProvider.authStateChanges,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.active) {
              User? user = snapshot.data;
              if (user == null) {
                return const AuthScreen();
              } else {
                return const HomeScreen();
              }
            }
            return const SplashScreen();
          },
        );
      },
    );
  }
}
