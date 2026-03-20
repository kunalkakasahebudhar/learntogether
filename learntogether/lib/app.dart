import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/home_provider.dart';
import 'package:learntogether/providers/auth_provider.dart';
import 'package:learntogether/providers/profile_provider.dart';
import 'package:learntogether/providers/study_room_provider.dart';
import 'package:learntogether/providers/verification_provider.dart';
import 'package:learntogether/providers/message_provider.dart';
import 'package:learntogether/providers/meeting_provider.dart';
import 'package:learntogether/providers/chat_provider.dart';
import 'package:learntogether/providers/contact_provider.dart';
import 'package:learntogether/providers/app_provider.dart';
import 'package:learntogether/providers/achievement_provider.dart';
import 'package:learntogether/providers/settings_provider.dart';
import 'package:learntogether/providers/focus_provider.dart';
import 'package:learntogether/providers/call_provider.dart';
import 'package:learntogether/shared/widgets/call_listener.dart';
import 'config/app_routes.dart';
import 'config/app_theme.dart';

// Screens
import 'package:learntogether/screens/intro/onboarding_screen.dart';
import 'package:learntogether/screens/auth/auth_screen.dart';
import 'package:learntogether/screens/auth/verification_screen.dart';
import 'package:learntogether/screens/auth/success_screen.dart';
import 'package:learntogether/screens/home/home_screen.dart';
import 'package:learntogether/screens/study/create_room/create_room_screen.dart';
import 'package:learntogether/screens/study/join_room/join_room_screen.dart';
import 'package:learntogether/screens/study/upload_notes/upload_notes_screen.dart';
import 'package:learntogether/screens/focus/focus_screen.dart';
import 'package:learntogether/screens/auth/auth_wrapper.dart';

// Root widget (MaterialApp, themes, routes)
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => StudyRoomProvider()),
        ChangeNotifierProvider(create: (_) => VerificationProvider()),
        ChangeNotifierProvider(create: (_) => MessageProvider()),
        ChangeNotifierProvider(create: (_) => MeetingProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => ContactProvider()),
        ChangeNotifierProvider(create: (_) => AppProvider()..startSession()),
        ChangeNotifierProvider(create: (_) => AchievementProvider()),
        ChangeNotifierProvider(create: (_) => FocusProvider()),
        ChangeNotifierProvider(create: (_) => CallProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            title: 'LearnTogether',
            debugShowCheckedModeBanner: false,
            theme: settingsProvider.isDarkMode
                ? AppTheme.darkTheme
                : AppTheme.lightTheme,
            themeMode: settingsProvider.isDarkMode
                ? ThemeMode.dark
                : ThemeMode.light,
            locale: settingsProvider.locale,
            supportedLocales: const [
              Locale('en', 'US'),
              Locale('es', 'ES'),
              Locale('fr', 'FR'),
              Locale('de', 'DE'),
              Locale('hi', 'IN'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) => Stack(
              children: [
                child!,
                CallListener(),
              ],
            ),
            initialRoute: '/',
            routes: {
              '/': (context) => const AuthWrapper(),
              AppRoutes.onboarding: (context) => const OnboardingScreen(),
              AppRoutes.auth: (context) => const AuthScreen(),
              AppRoutes.verification: (context) => const VerificationScreen(),
              AppRoutes.success: (context) => const SuccessScreen(),
              AppRoutes.home: (context) => const HomeScreen(),
              AppRoutes.createRoom: (context) => const CreateRoomScreen(),
              AppRoutes.joinRoom: (context) => const JoinRoomScreen(),
              AppRoutes.uploadNotes: (context) => const UploadNotesScreen(),
              AppRoutes.focus: (context) => const FocusScreen(),
            },
          );
        },
      ),
    );
  }
}
