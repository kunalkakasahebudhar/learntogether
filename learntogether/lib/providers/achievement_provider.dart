import 'package:flutter/material.dart';
import 'package:learntogether/models/achievement_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AchievementProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  DateTime _accountCreatedDate = DateTime.now();
  int _totalSessions = 0;
  int _totalMinutes = 0;

  List<Achievement> _achievements = [];

  List<Achievement> get achievements => _achievements;
  int get unlockedCount => _achievements.where((a) => a.isUnlocked).length;
  int get totalCount => _achievements.length;

  AchievementProvider() {
    _initializeAchievements();
    _listenToUserStats();
  }

  void _listenToUserStats() {
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        _db.collection('users').doc(user.uid).snapshots().listen((snapshot) {
          if (snapshot.exists) {
            final data = snapshot.data()!;
            _totalSessions = data['sessionsCount'] ?? 0;
            _totalMinutes = data['totalMinutes'] ?? 0;
            _accountCreatedDate =
                (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
            _checkAndUnlockAchievements();
          }
        });
      }
    });
  }

  void _initializeAchievements() {
    _achievements = [
      Achievement(
        id: 'month_1',
        title: '1 Month Streak',
        description: 'Complete 1 month of learning',
        icon: '🌟',
        requiredMonths: 1,
        type: AchievementType.timeBased,
      ),
      Achievement(
        id: 'session_10',
        title: 'First Steps',
        description: 'Complete 10 study sessions',
        icon: '🚀',
        requiredSessions: 10,
        type: AchievementType.sessionBased,
      ),
      Achievement(
        id: 'minutes_100',
        title: 'Getting Started',
        description: 'Study for 100 minutes total',
        icon: '⏰',
        requiredMinutes: 100,
        type: AchievementType.minuteBased,
      ),
      Achievement(
        id: 'special_first_session',
        title: 'First Session',
        description: 'Complete your first study session',
        icon: '🎯',
        requiredSessions: 1,
        type: AchievementType.special,
      ),
    ];
  }

  void _checkAndUnlockAchievements() {
    final now = DateTime.now();
    final monthsSinceCreation =
        now.difference(_accountCreatedDate).inDays ~/ 30;

    for (int i = 0; i < _achievements.length; i++) {
      final achievement = _achievements[i];
      bool shouldUnlock = false;

      switch (achievement.type) {
        case AchievementType.timeBased:
          shouldUnlock = monthsSinceCreation >= achievement.requiredMonths;
          break;
        case AchievementType.sessionBased:
          shouldUnlock = _totalSessions >= achievement.requiredSessions;
          break;
        case AchievementType.minuteBased:
          shouldUnlock = _totalMinutes >= achievement.requiredMinutes;
          break;
        case AchievementType.special:
          if (achievement.id == 'special_first_session') {
            shouldUnlock = _totalSessions >= 1;
          }
          break;
      }

      if (shouldUnlock && !achievement.isUnlocked) {
        _achievements[i] = achievement.copyWith(
          isUnlocked: true,
          unlockedDate: now,
        );
      }
    }
    notifyListeners();
  }

  List<Achievement> getAchievementsByType(AchievementType type) {
    return _achievements.where((a) => a.type == type).toList();
  }

  List<Achievement> get unlockedAchievements {
    return _achievements.where((a) => a.isUnlocked).toList();
  }

  List<Achievement> get lockedAchievements {
    return _achievements.where((a) => !a.isUnlocked).toList();
  }

  double getProgress(Achievement achievement) {
    final now = DateTime.now();
    final monthsSinceCreation =
        now.difference(_accountCreatedDate).inDays ~/ 30;

    switch (achievement.type) {
      case AchievementType.timeBased:
        if (achievement.requiredMonths == 0) return 1.0;
        return (monthsSinceCreation / achievement.requiredMonths).clamp(
          0.0,
          1.0,
        );
      case AchievementType.sessionBased:
        if (achievement.requiredSessions == 0) return 1.0;
        return (_totalSessions / achievement.requiredSessions).clamp(0.0, 1.0);
      case AchievementType.minuteBased:
        if (achievement.requiredMinutes == 0) return 1.0;
        return (_totalMinutes / achievement.requiredMinutes).clamp(0.0, 1.0);
      case AchievementType.special:
        return achievement.isUnlocked ? 1.0 : 0.0;
    }
  }

  String getProgressText(Achievement achievement) {
    final now = DateTime.now();
    final monthsSinceCreation =
        now.difference(_accountCreatedDate).inDays ~/ 30;

    switch (achievement.type) {
      case AchievementType.timeBased:
        return '$monthsSinceCreation / ${achievement.requiredMonths} months';
      case AchievementType.sessionBased:
        return '$_totalSessions / ${achievement.requiredSessions} sessions';
      case AchievementType.minuteBased:
        return '$_totalMinutes / ${achievement.requiredMinutes} minutes';
      case AchievementType.special:
        return achievement.isUnlocked ? 'Unlocked!' : 'Locked';
    }
  }

  // Method to update stats (called from focus mode completion)
  Future<void> updateStats(int addedMinutes) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _db.collection('users').doc(uid).update({
      'totalMinutes': FieldValue.increment(addedMinutes),
      'sessionsCount': FieldValue.increment(1),
    });
  }
}
