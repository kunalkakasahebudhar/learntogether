// ignore: unused_import
import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'LearnTogether';
  static const String appVersion = '1.0.0';

  // Firestore Collection Names
  static const String usersCollection = 'users';
  static const String dailyStatsCollection = 'daily_stats';
  static const String meetingsCollection = 'meetings';
  static const String groupsCollection = 'groups';
  static const String messagesSubCollection = 'messages';
  static const String directChatsCollection = 'direct_chats';
  static const String studyRoomsCollection = 'study_rooms';
  static const String achievementsCollection = 'achievements';

  // Durations
  static const Duration splashDuration = Duration(seconds: 3);
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration fastAnimationDuration = Duration(milliseconds: 200);
  static const Duration slowAnimationDuration = Duration(milliseconds: 500);

  // Padding & Spacing
  static const double defaultPadding = 20.0;
  static const double smallPadding = 12.0;
  static const double largePadding = 30.0;
  static const double defaultRadius = 16.0;
  static const double cardRadius = 24.0;

  // Strings
  static const String welcomeMessage = 'Welcome to LearnTogether';
  static const String loginTitle = 'Login';
  static const String registerTitle = 'Register';
  static const String profileTitle = 'My Profile';
  static const String editProfileTitle = 'Edit Profile';
  static const String settingsTitle = 'Settings';
  static const String calendarTitle = 'Calendar';
  static const String focusModeTitle = 'Focus Mode';
  static const String messagesTitle = 'Messages';

  // Validation Patterns
  static final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
  );

  // Asset Paths (Placeholders for now)
  static const String logoPath = 'assets/images/logo.png';
  static const String placeholderAvatar = '👩‍🎓';

  // Shared Preferences Keys
  static const String keyIsDarkMode = 'is_dark_mode';
  static const String keyLanguage = 'selected_language';
  static const String keyDailyGoal = 'daily_study_goal';
  static const String keyUserUid = 'user_uid';
}
