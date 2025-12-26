import 'package:flutter/material.dart';
import 'package:learntogether/models/achievement_model.dart';

class AchievementProvider extends ChangeNotifier {
  final DateTime _accountCreatedDate = DateTime.now().subtract(
    const Duration(days: 45),
  ); // Mock: Account created 45 days ago
  final int _totalSessions = 25; // Mock data
  final int _totalMinutes = 1200; // Mock data

  List<Achievement> _achievements = [];

  List<Achievement> get achievements => _achievements;
  int get unlockedCount => _achievements.where((a) => a.isUnlocked).length;
  int get totalCount => _achievements.length;

  AchievementProvider() {
    _initializeAchievements();
    _checkAndUnlockAchievements();
  }

  void _initializeAchievements() {
    _achievements = [
      // Time-based achievements (months)
      Achievement(
        id: 'month_1',
        title: '1 Month Streak',
        description: 'Complete 1 month of learning',
        icon: '🌟',
        requiredMonths: 1,
        type: AchievementType.timeBased,
      ),
      Achievement(
        id: 'month_2',
        title: '2 Month Champion',
        description: 'Complete 2 months of consistent learning',
        icon: '⭐',
        requiredMonths: 2,
        type: AchievementType.timeBased,
      ),
      Achievement(
        id: 'month_3',
        title: '3 Month Master',
        description: 'Complete 3 months of dedication',
        icon: '🏆',
        requiredMonths: 3,
        type: AchievementType.timeBased,
      ),
      Achievement(
        id: 'month_6',
        title: 'Half Year Hero',
        description: 'Complete 6 months of learning journey',
        icon: '🎖️',
        requiredMonths: 6,
        type: AchievementType.timeBased,
      ),
      Achievement(
        id: 'month_12',
        title: '1 Year Legend',
        description: 'Complete a full year of learning',
        icon: '👑',
        requiredMonths: 12,
        type: AchievementType.timeBased,
      ),

      // Session-based achievements
      Achievement(
        id: 'session_10',
        title: 'First Steps',
        description: 'Complete 10 study sessions',
        icon: '🚀',
        requiredSessions: 10,
        type: AchievementType.sessionBased,
      ),
      Achievement(
        id: 'session_50',
        title: 'Dedicated Learner',
        description: 'Complete 50 study sessions',
        icon: '📚',
        requiredSessions: 50,
        type: AchievementType.sessionBased,
      ),
      Achievement(
        id: 'session_100',
        title: 'Century Club',
        description: 'Complete 100 study sessions',
        icon: '💯',
        requiredSessions: 100,
        type: AchievementType.sessionBased,
      ),
      Achievement(
        id: 'session_500',
        title: 'Study Warrior',
        description: 'Complete 500 study sessions',
        icon: '⚔️',
        requiredSessions: 500,
        type: AchievementType.sessionBased,
      ),

      // Minute-based achievements
      Achievement(
        id: 'minutes_100',
        title: 'Getting Started',
        description: 'Study for 100 minutes total',
        icon: '⏰',
        requiredMinutes: 100,
        type: AchievementType.minuteBased,
      ),
      Achievement(
        id: 'minutes_500',
        title: 'Time Investor',
        description: 'Study for 500 minutes total',
        icon: '⌚',
        requiredMinutes: 500,
        type: AchievementType.minuteBased,
      ),
      Achievement(
        id: 'minutes_1000',
        title: 'Thousand Minutes',
        description: 'Study for 1000 minutes total',
        icon: '🕐',
        requiredMinutes: 1000,
        type: AchievementType.minuteBased,
      ),
      Achievement(
        id: 'minutes_5000',
        title: 'Time Master',
        description: 'Study for 5000 minutes total',
        icon: '⏳',
        requiredMinutes: 5000,
        type: AchievementType.minuteBased,
      ),
      Achievement(
        id: 'minutes_10000',
        title: 'Ten Thousand Hours',
        description: 'Study for 10000 minutes total',
        icon: '🏅',
        requiredMinutes: 10000,
        type: AchievementType.minuteBased,
      ),

      // Special achievements
      Achievement(
        id: 'special_first_session',
        title: 'First Session',
        description: 'Complete your first study session',
        icon: '🎯',
        requiredSessions: 1,
        type: AchievementType.special,
      ),
      Achievement(
        id: 'special_early_bird',
        title: 'Early Bird',
        description: 'Study before 8 AM',
        icon: '🌅',
        type: AchievementType.special,
      ),
      Achievement(
        id: 'special_night_owl',
        title: 'Night Owl',
        description: 'Study after 10 PM',
        icon: '🦉',
        type: AchievementType.special,
      ),
      Achievement(
        id: 'special_weekend_warrior',
        title: 'Weekend Warrior',
        description: 'Study on both Saturday and Sunday',
        icon: '🎮',
        type: AchievementType.special,
      ),
      Achievement(
        id: 'special_perfect_week',
        title: 'Perfect Week',
        description: 'Study every day for a week',
        icon: '💎',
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
          // Special achievements would have custom logic
          // For now, unlock some randomly for demo
          shouldUnlock =
              achievement.id == 'special_first_session' ||
              achievement.id == 'special_early_bird';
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

  // Get achievements by category
  List<Achievement> getAchievementsByType(AchievementType type) {
    return _achievements.where((a) => a.type == type).toList();
  }

  // Get unlocked achievements
  List<Achievement> get unlockedAchievements {
    return _achievements.where((a) => a.isUnlocked).toList();
  }

  // Get locked achievements
  List<Achievement> get lockedAchievements {
    return _achievements.where((a) => !a.isUnlocked).toList();
  }

  // Calculate progress for an achievement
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

  // Get progress text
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
}
