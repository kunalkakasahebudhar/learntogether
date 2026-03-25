import 'package:flutter/material.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:learntogether/services/notification_service.dart';

class AppProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  DateTime? _sessionStartTime;
  int _totalMinutesToday = 0;
  DateTime _lastTrackedDate = DateTime.now();
  bool _goalCompletedNotified = false;

  final List<int> _dailyMinutes = List.filled(7, 0);
  Timer? _updateTimer;

  int get totalMinutesToday => _totalMinutesToday;

  List<int> get weeklyMinutes {
    _checkAndResetDay();
    return _getWeeklyMinutesAligned();
  }

  int get weeklyTotal {
    final minutes = weeklyMinutes;
    if (minutes.isEmpty) return 0;
    return minutes.reduce((a, b) => a + b);
  }

  AppProvider() {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        _listenToDailyStats(user.uid);
      } else {
        _totalMinutesToday = 0;
        _dailyMinutes.fillRange(0, 7, 0);
        notifyListeners();
      }
    });
  }

  double _growthPercentage = 0.0;

  double get growthPercentage => _growthPercentage;

  void _listenToDailyStats(String uid) {
    _db
        .collection('users')
        .doc(uid)
        .collection('daily_stats')
        .orderBy('date', descending: true)
        .limit(14)
        .snapshots()
        .listen((snapshot) {
          _dailyMinutes.fillRange(0, 7, 0);
          int currentWeekMinutes = 0;
          int lastWeekMinutes = 0;

          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final todayStr = "${now.year}-${now.month}-${now.day}";

          debugPrint("📊 Fetching daily stats for user: $uid");
          debugPrint("📅 Today: $todayStr");

          for (var doc in snapshot.docs) {
            final data = doc.data();
            final dateStr = doc.id;
            final minutes = (data['minutes'] as num?)?.toInt() ?? 0;
            final timestamp = data['date'] as Timestamp?;

            if (timestamp == null) continue;

            DateTime docDate = timestamp.toDate();
            DateTime normalizedDocDate = DateTime(
              docDate.year,
              docDate.month,
              docDate.day,
            );
            int daysAgo = today.difference(normalizedDocDate).inDays;

            if (daysAgo >= 0 && daysAgo < 7) {
              _dailyMinutes[daysAgo] = minutes;
              currentWeekMinutes += minutes;

              debugPrint("  ✅ Day $daysAgo ago ($dateStr): $minutes minutes");

              if (dateStr == todayStr) {
                _totalMinutesToday = minutes;
              }
            } else if (daysAgo >= 7 && daysAgo < 14) {
              lastWeekMinutes += minutes;
            }
          }

          debugPrint("📈 Weekly total: $currentWeekMinutes minutes");
          debugPrint("📊 Daily minutes array: $_dailyMinutes");

          if (lastWeekMinutes > 0) {
            _growthPercentage =
                ((currentWeekMinutes - lastWeekMinutes) / lastWeekMinutes) *
                100;
          } else if (currentWeekMinutes > 0) {
            _growthPercentage = 100.0;
          } else {
            _growthPercentage = 0.0;
          }

          notifyListeners();
        });
  }

  void startSession() {
    _sessionStartTime = DateTime.now();
    _checkAndResetDay();
    _updateTimer?.cancel();
    _updateTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      updateSessionTime();
      _saveCurrentSessionToFirestore();
    });
  }

  void checkGoalCompletion(int goalMinutes) {
    if (_goalCompletedNotified) return;

    final currentTotal = getCurrentSessionMinutes();
    if (currentTotal >= goalMinutes && goalMinutes > 0) {
      _goalCompletedNotified = true;
      NotificationService.showNotification(
        id: 1,
        title: 'Daily Goal Achieved! 🎉',
        body:
            'Congratulations! You have completed your study goal of $goalMinutes minutes.',
      );
    }
  }

  void endSession() {
    if (_sessionStartTime != null) {
      final now = DateTime.now();
      final duration = now.difference(_sessionStartTime!);
      final addedMinutes = duration.inMinutes;

      _updateStatsInFirestore(addedMinutes);

      _sessionStartTime = null;
      _updateTimer?.cancel();
      notifyListeners();
    }
  }

  Future<void> _saveCurrentSessionToFirestore() async {
    if (_sessionStartTime == null) return;
    final minutes = DateTime.now().difference(_sessionStartTime!).inMinutes;
    if (minutes <= 0) return;
    await _updateStatsInFirestore(minutes);
    // Reset session start so we don't double-count
    _sessionStartTime = DateTime.now();
  }

  Future<void> _updateStatsInFirestore(int minutes) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || minutes <= 0) return;

    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month}-${now.day}";

    final docRef = _db
        .collection('users')
        .doc(uid)
        .collection('daily_stats')
        .doc(todayStr);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) {
        transaction.set(docRef, {
          'minutes': minutes,
          'date': FieldValue.serverTimestamp(),
        });
      } else {
        transaction.update(docRef, {'minutes': FieldValue.increment(minutes)});
      }

      // Calculate and update streak
      await _updateStreak(uid, transaction);

      // Also update total user minutes
      transaction.update(_db.collection('users').doc(uid), {
        'totalMinutes': FieldValue.increment(minutes),
        'sessionsCount': FieldValue.increment(1),
      });
    });
  }

  Future<void> _updateStreak(String uid, Transaction transaction) async {
    try {
      final userDoc = await transaction.get(_db.collection('users').doc(uid));

      if (!userDoc.exists) return;

      final userData = userDoc.data()!;
      final currentStreak = (userData['streakDays'] as num?)?.toInt() ?? 0;
      final lastStudyDateStr = userData['lastStudyDate'] as String?;

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final todayStr = "${today.year}-${today.month}-${today.day}";

      // If no last study date, start new streak
      if (lastStudyDateStr == null) {
        transaction.update(_db.collection('users').doc(uid), {
          'streakDays': 1,
          'lastStudyDate': todayStr,
        });
        debugPrint("🔥 New streak started: 1 day");
        return;
      }

      // Parse last study date
      final parts = lastStudyDateStr.split('-');
      if (parts.length != 3) return;

      final lastStudyDate = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );

      final daysDifference = today.difference(lastStudyDate).inDays;

      if (daysDifference == 0) {
        // Same day, no streak change
        debugPrint("🔥 Streak maintained (same day): $currentStreak days");
      } else if (daysDifference == 1) {
        // Consecutive day, increment streak
        final newStreak = currentStreak + 1;
        transaction.update(_db.collection('users').doc(uid), {
          'streakDays': newStreak,
          'lastStudyDate': todayStr,
        });
        debugPrint("🔥 Streak increased: $newStreak days");
      } else {
        // Streak broken, start new
        transaction.update(_db.collection('users').doc(uid), {
          'streakDays': 1,
          'lastStudyDate': todayStr,
        });
        debugPrint("🔥 Streak broken, new streak started: 1 day");
      }
    } catch (e) {
      debugPrint("❌ Error updating streak: $e");
    }
  }

  void updateSessionTime() {
    if (_sessionStartTime != null) {
      _checkAndResetDay();
      final duration = DateTime.now().difference(_sessionStartTime!);
      final currentMinutes = duration.inMinutes;
      if (currentMinutes > 0) {
        // We don't update DB every 30s to avoid cost, just local UI
        notifyListeners();
      }
    }
  }

  int getCurrentSessionMinutes() {
    if (_sessionStartTime == null) return _totalMinutesToday;
    final duration = DateTime.now().difference(_sessionStartTime!);
    return _totalMinutesToday + duration.inMinutes;
  }

  void _checkAndResetDay() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastTracked = DateTime(
      _lastTrackedDate.year,
      _lastTrackedDate.month,
      _lastTrackedDate.day,
    );

    if (today.isAfter(lastTracked)) {
      _totalMinutesToday = 0;
      _goalCompletedNotified = false;
      _lastTrackedDate = now;
      notifyListeners();
    }
  }

  List<int> _getWeeklyMinutesAligned() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final aligned = List<int>.filled(7, 0);

    // _dailyMinutes[0] = today, [1] = yesterday, [2] = 2 days ago, etc.
    // Chart needs: aligned[0] = Monday, [1] = Tuesday, ..., [6] = Sunday

    for (
      int daysAgo = 0;
      daysAgo < 7 && daysAgo < _dailyMinutes.length;
      daysAgo++
    ) {
      // Calculate the actual date for this "daysAgo"
      final date = today.subtract(Duration(days: daysAgo));

      // Get the weekday (1 = Monday, 7 = Sunday)
      final weekday = date.weekday;

      // Convert to chart index (0 = Monday, 6 = Sunday)
      final chartIndex = weekday - 1;

      // Get minutes for this day
      int minutes = _dailyMinutes[daysAgo];

      // If this is today, include current active session
      if (daysAgo == 0) {
        minutes = getCurrentSessionMinutes();
      }

      // Set the minutes in the aligned array
      aligned[chartIndex] = minutes;
    }

    return aligned;
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }
}
