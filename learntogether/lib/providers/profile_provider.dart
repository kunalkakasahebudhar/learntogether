import 'package:flutter/material.dart';
import 'package:learntogether/models/user_profile.dart';

class ProfileProvider extends ChangeNotifier {
  UserProfile _userProfile = UserProfile(
    name: 'Alex Johnson',
    email: 'student@university.edu',
    avatar: '👩',
    studyLevel: 'College',
    interestedSubjects: ['Mathematics', 'Physics', 'Computer Science'],
  );

  UserProfile get userProfile => _userProfile;

  // Available avatars
  static const List<String> girlAvatars = [
    '👩',
    '👧',
    '👱‍♀️',
    '👩‍🦰',
    '👩‍🦱',
    '👩‍🦳',
    '🧕',
    '👸',
    '🤴',
    '👩‍🎓',
    '👩‍💼',
    '👩‍🔬',
  ];

  static const List<String> boyAvatars = [
    '👨',
    '👦',
    '👱‍♂️',
    '👨‍🦰',
    '👨‍🦱',
    '👨‍🦳',
    '🧔',
    '🤴',
    '👨‍🎓',
    '👨‍💼',
    '👨‍🔬',
    '🧑‍💻',
  ];

  void updateProfile({
    String? name,
    String? email,
    String? avatar,
    String? studyLevel,
    List<String>? interestedSubjects,
  }) {
    _userProfile = _userProfile.copyWith(
      name: name,
      email: email,
      avatar: avatar,
      studyLevel: studyLevel,
      interestedSubjects: interestedSubjects,
    );
    notifyListeners();
  }

  void updateAvatar(String avatar) {
    _userProfile = _userProfile.copyWith(avatar: avatar);
    notifyListeners();
  }

  void updateName(String name) {
    _userProfile = _userProfile.copyWith(name: name);
    notifyListeners();
  }

  void updateEmail(String email) {
    _userProfile = _userProfile.copyWith(email: email);
    notifyListeners();
  }

  void updateStudyLevel(String studyLevel) {
    _userProfile = _userProfile.copyWith(studyLevel: studyLevel);
    notifyListeners();
  }

  void updateInterestedSubjects(List<String> subjects) {
    _userProfile = _userProfile.copyWith(interestedSubjects: subjects);
    notifyListeners();
  }

  void addSubject(String subject) {
    final subjects = List<String>.from(_userProfile.interestedSubjects);
    if (!subjects.contains(subject)) {
      subjects.add(subject);
      updateInterestedSubjects(subjects);
    }
  }

  void removeSubject(String subject) {
    final subjects = List<String>.from(_userProfile.interestedSubjects);
    subjects.remove(subject);
    updateInterestedSubjects(subjects);
  }
}
