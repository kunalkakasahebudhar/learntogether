import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isDarkMode = false;
  String _selectedLanguage = 'English';
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  int _dailyGoalMinutes = 60;
  bool _isFirstTime = true;
  bool _isInitialized = false;

  bool get isDarkMode => _isDarkMode;
  String get selectedLanguage => _selectedLanguage;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get soundEnabled => _soundEnabled;
  int get dailyGoalMinutes => _dailyGoalMinutes;
  bool get isFirstTime => _isFirstTime;
  bool get isInitialized => _isInitialized;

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
      case 'Marathi':
        return const Locale('mr', 'IN');
      default:
        return const Locale('en', 'US');
    }
  }

  SettingsProvider() {
    _initPreferences();
    _listenToAuthChanges();
  }

  Future<void> _initPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isFirstTime = prefs.getBool('isFirstTime') ?? true;
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setFirstTime(bool value) async {
    _isFirstTime = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isFirstTime', value);
    notifyListeners();
  }

  void _listenToAuthChanges() {
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        _listenToSettings(user.uid);
      }
    });
  }

  void _listenToSettings(String uid) {
    _db
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('preferences')
        .snapshots()
        .listen((snapshot) {
          if (snapshot.exists) {
            final data = snapshot.data()!;
            _isDarkMode = data['isDarkMode'] ?? false;
            _selectedLanguage = data['selectedLanguage'] ?? 'English';
            _notificationsEnabled = data['notificationsEnabled'] ?? true;
            _soundEnabled = data['soundEnabled'] ?? true;
            _dailyGoalMinutes = data['dailyGoalMinutes'] ?? 60;
            notifyListeners();
          }
        });
  }

  Future<void> _updateSetting(String key, dynamic value) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _db
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('preferences')
        .set({key: value}, SetOptions(merge: true));
  }

  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    _updateSetting('isDarkMode', value);
    notifyListeners();
  }

  void setLanguage(String language) {
    _selectedLanguage = language;
    _updateSetting('selectedLanguage', language);
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    _updateSetting('notificationsEnabled', value);
    notifyListeners();
  }

  void toggleSound(bool value) {
    _soundEnabled = value;
    _updateSetting('soundEnabled', value);
    notifyListeners();
  }

  void setDailyGoal(int minutes) {
    _dailyGoalMinutes = minutes;
    _updateSetting('dailyGoalMinutes', minutes);
    notifyListeners();
  }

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
