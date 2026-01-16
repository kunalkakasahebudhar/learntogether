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

              if (dateStr == todayStr) {
                _totalMinutesToday = minutes;
              }
            } else if (daysAgo >= 7 && daysAgo < 14) {
              lastWeekMinutes += minutes;
            }
          }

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
    _updateTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      updateSessionTime();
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

      // Also update total user minutes
      transaction.update(_db.collection('users').doc(uid), {
        'totalMinutes': FieldValue.increment(minutes),
        'sessionsCount': FieldValue.increment(1),
      });
    });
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
    final weekday = now.weekday; // 1 = Mon, 7 = Sun
    final aligned = List<int>.filled(7, 0);

    for (int i = 0; i < 7; i++) {
      int daysAgo = i;
      int targetWeekday = weekday - daysAgo;
      if (targetWeekday <= 0) targetWeekday += 7;
      int arrayIndex = targetWeekday - 1;

      if (i < _dailyMinutes.length) {
        // Only include data from the current week (from Monday until today)
        // arrayIndex >= weekday means this day (e.g. Sunday) is in the "future"
        // relative to today (e.g. Wednesday) in a Mon-Sun calendar view.
        bool isFutureDay = arrayIndex >= weekday;
        if (!isFutureDay) {
          int minutes = _dailyMinutes[i];

          // If this is today's slot, add current active session time
          if (i == 0) {
            minutes = getCurrentSessionMinutes();
          }

          aligned[arrayIndex] = minutes;
        }
      }
    }
    return aligned;
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }
}
