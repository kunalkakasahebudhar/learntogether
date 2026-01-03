import 'package:flutter/material.dart';
import 'dart:async';
import 'package:learntogether/services/notification_service.dart';

class AppProvider extends ChangeNotifier {
  DateTime? _sessionStartTime;
  int _totalMinutesToday = 0;
  DateTime _lastTrackedDate = DateTime.now();
  bool _goalCompletedNotified = false;

  // Store daily minutes for the past 7 days (index 0 = today, 6 = 6 days ago)
  final List<int> _dailyMinutes = List.filled(7, 0);

  // Timer to update session time periodically
  Timer? _updateTimer;

  int get totalMinutesToday => _totalMinutesToday;

  // Get daily minutes for the past 7 days (Mon-Sun)
  List<int> get weeklyMinutes {
    _checkAndResetDay();
    return _getWeeklyMinutesAligned();
  }

  // Get total minutes for the week
  int get weeklyTotal => _dailyMinutes.reduce((a, b) => a + b);

  AppProvider() {
    _initializeMockData();
  }

  void _initializeMockData() {
    // Initialize with some mock data for demonstration
    // In a real app, this would load from persistent storage
    _dailyMinutes[0] = 0; // Today (will be updated in real-time)
    _dailyMinutes[1] = 45; // Yesterday
    _dailyMinutes[2] = 80; // 2 days ago
    _dailyMinutes[3] = 120; // 3 days ago
    _dailyMinutes[4] = 60; // 4 days ago
    _dailyMinutes[5] = 95; // 5 days ago
    _dailyMinutes[6] = 110; // 6 days ago
  }

  void startSession() {
    _sessionStartTime = DateTime.now();
    _checkAndResetDay();

    // Start periodic updates every minute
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
      final duration = DateTime.now().difference(_sessionStartTime!);
      _totalMinutesToday += duration.inMinutes;
      _dailyMinutes[0] = _totalMinutesToday;
      _sessionStartTime = null;
      _updateTimer?.cancel();
      notifyListeners();
    }
  }

  void updateSessionTime() {
    if (_sessionStartTime != null) {
      _checkAndResetDay();
      final duration = DateTime.now().difference(_sessionStartTime!);
      final currentMinutes = duration.inMinutes;
      if (currentMinutes > 0) {
        _dailyMinutes[0] = _totalMinutesToday + currentMinutes;
        notifyListeners();
      }
    }
  }

  int getCurrentSessionMinutes() {
    if (_sessionStartTime == null) return _totalMinutesToday;
    final duration = DateTime.now().difference(_sessionStartTime!);
    return _totalMinutesToday + duration.inMinutes;
  }

  // Check if the day has changed and reset if needed
  void _checkAndResetDay() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastTracked = DateTime(
      _lastTrackedDate.year,
      _lastTrackedDate.month,
      _lastTrackedDate.day,
    );

    if (today.isAfter(lastTracked)) {
      final daysDifference = today.difference(lastTracked).inDays;

      // Shift the array to the right by daysDifference
      for (int i = 0; i < daysDifference && i < 7; i++) {
        // Move all elements one position to the right
        for (int j = 6; j > 0; j--) {
          _dailyMinutes[j] = _dailyMinutes[j - 1];
        }
        // Reset today's minutes
        _dailyMinutes[0] = 0;
      }

      _totalMinutesToday = 0;
      _goalCompletedNotified = false;
      _lastTrackedDate = now;
      notifyListeners();
    }
  }

  // Get weekly minutes aligned to Mon-Sun
  List<int> _getWeeklyMinutesAligned() {
    final now = DateTime.now();
    final weekday = now.weekday; // 1 = Monday, 7 = Sunday (today's weekday)

    // Create array for Mon-Sun
    final aligned = List<int>.filled(7, 0);

    // Map the daily minutes to the correct day of the week
    for (int i = 0; i < 7; i++) {
      // Calculate which day of the week this index represents
      int daysAgo = i;
      int targetWeekday = weekday - daysAgo;

      if (targetWeekday <= 0) {
        targetWeekday += 7;
      }

      // targetWeekday is now 1-7 (Mon-Sun)
      // Convert to 0-6 index (Mon=0, Sun=6)
      int arrayIndex = targetWeekday - 1;

      // Only show data if:
      // 1. We have data for this day (i < _dailyMinutes.length)
      // 2. This day is not in the future (arrayIndex < weekday - 1 means past day, arrayIndex == weekday - 1 means today)
      if (i < _dailyMinutes.length) {
        // Check if this is a future day in the current week
        // arrayIndex is 0-6 (Mon-Sun), weekday is 1-7 (Mon-Sun)
        // If arrayIndex >= weekday, it's a future day in this week
        bool isFutureDay = arrayIndex >= weekday;

        if (!isFutureDay) {
          aligned[arrayIndex] = _dailyMinutes[i];
        }
        // Future days remain 0 (already initialized)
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
