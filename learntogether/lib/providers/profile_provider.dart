import 'package:flutter/material.dart';

class ProfileProvider extends ChangeNotifier {
  // User data
  String _name = 'Anya Sharma';
  String _email = 'anya.sharma@email.com';
  String _phone = '(555) 123-4567';
  String _bio = 'Student & Community Builder';
  String _profileImagePath = 'assets/images/profile_pic.png';

  // Settings
  bool _isPrivacyEnabled = true;
  bool _notificationsEnabled = true;
  String _selectedTheme = 'Light';

  // Statistics
  int _studyRoomsCount = 28;
  int _savedRoomsCount = 12;
  int _completedSessionsCount = 45;

  // Getters
  String get name => _name;
  String get email => _email;
  String get phone => _phone;
  String get bio => _bio;
  String get profileImagePath => _profileImagePath;
  bool get isPrivacyEnabled => _isPrivacyEnabled;
  bool get notificationsEnabled => _notificationsEnabled;
  String get selectedTheme => _selectedTheme;
  int get studyRoomsCount => _studyRoomsCount;
  int get savedRoomsCount => _savedRoomsCount;
  int get completedSessionsCount => _completedSessionsCount;

  // Update profile data
  void updateProfile({
    String? name,
    String? email,
    String? phone,
    String? bio,
  }) {
    if (name != null) _name = name;
    if (email != null) _email = email;
    if (phone != null) _phone = phone;
    if (bio != null) _bio = bio;
    notifyListeners();
  }

  // Update profile image
  void updateProfileImage(String imagePath) {
    _profileImagePath = imagePath;
    notifyListeners();
  }

  // Toggle privacy setting
  void togglePrivacy(bool value) {
    _isPrivacyEnabled = value;
    notifyListeners();
  }

  // Toggle notifications
  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  // Change theme
  void changeTheme(String theme) {
    _selectedTheme = theme;
    notifyListeners();
  }

  // Logout
  Future<void> logout() async {
    // TODO: Implement logout logic (clear tokens, etc.)
    await Future.delayed(const Duration(milliseconds: 500));
    reset();
  }

  // Reset to default values
  void reset() {
    _name = '';
    _email = '';
    _phone = '';
    _bio = '';
    _profileImagePath = 'assets/images/profile_pic.png';
    _isPrivacyEnabled = true;
    _notificationsEnabled = true;
    _selectedTheme = 'Light';
    _studyRoomsCount = 0;
    _savedRoomsCount = 0;
    _completedSessionsCount = 0;
    notifyListeners();
  }

  // Load user data (from API or local storage)
  Future<void> loadUserData() async {
    // TODO: Implement API call to fetch user data
    await Future.delayed(const Duration(seconds: 1));
    // Simulated data is already set in initial values
    notifyListeners();
  }
}
