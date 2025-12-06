import 'package:flutter/material.dart';
import 'config/app_routes.dart';
import 'config/app_theme.dart';
import 'services/navigation_service.dart';

// Screens
import 'package:learntogether/screens/intro/splash_screen.dart';
import 'package:learntogether/screens/intro/onboarding_screen.dart';
import 'package:learntogether/screens/auth/auth_screen.dart';
import 'package:learntogether/screens/auth/verification_screen.dart';
import 'package:learntogether/screens/auth/success_screen.dart';

// Root widget (MaterialApp, themes, routes)
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LearnTogether',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      navigatorKey: NavigationService.navigatorKey,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.onboarding: (context) => const OnboardingScreen(),
        AppRoutes.auth: (context) => const AuthScreen(),
        AppRoutes.verification: (context) => const VerificationScreen(),
        AppRoutes.success: (context) => const SuccessScreen(),
      },
    );
  }
}
