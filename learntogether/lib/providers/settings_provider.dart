import 'package:flutter/material.dart';

class SettingsProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  String _selectedLanguage = 'English';
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _autoPlayVideos = false;
  int _dailyGoalMinutes = 60;

  // Getters
  bool get isDarkMode => _isDarkMode;
  String get selectedLanguage => _selectedLanguage;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get soundEnabled => _soundEnabled;
  bool get autoPlayVideos => _autoPlayVideos;
  int get dailyGoalMinutes => _dailyGoalMinutes;

  // Get locale based on selected language
  Locale get locale {
    switch (_selectedLanguage) {
      case 'Spanish':
        return const Locale('es', 'ES');
      case 'French':
        return const Locale('fr', 'FR');
      case 'German':
        return const Locale('de', 'DE');
      case 'Hindi':
        return const Locale('hi', 'IN');
      default:
        return const Locale('en', 'US');
    }
  }

  // Setters
  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }

  void setLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void toggleSound(bool value) {
    _soundEnabled = value;
    notifyListeners();
  }

  void toggleAutoPlayVideos(bool value) {
    _autoPlayVideos = value;
    notifyListeners();
  }

  void setDailyGoal(int minutes) {
    _dailyGoalMinutes = minutes;
    notifyListeners();
  }

  // Get theme data
  ThemeData get themeData {
    if (_isDarkMode) {
      return ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF6B5FFF),
        scaffoldBackgroundColor: const Color(0xFF1A1A2E),
        cardColor: const Color(0xFF16213E),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6B5FFF),
          secondary: Color(0xFF4CAF50),
          surface: Color(0xFF16213E),
        ),
      );
    } else {
      return ThemeData.light().copyWith(
        primaryColor: const Color(0xFF6B5FFF),
        scaffoldBackgroundColor: const Color(0xFFF8F9FE),
        cardColor: Colors.white,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF6B5FFF),
          secondary: Color(0xFF4CAF50),
          surface: Colors.white,
        ),
      );
    }
  }
}
