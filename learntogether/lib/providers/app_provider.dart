import 'package:flutter/material.dart';

class AppProvider extends ChangeNotifier {
  DateTime? _sessionStartTime;
  int _totalMinutesToday = 0;

  int get totalMinutesToday => _totalMinutesToday;

  void startSession() {
    _sessionStartTime = DateTime.now();
  }

  void endSession() {
    if (_sessionStartTime != null) {
      final duration = DateTime.now().difference(_sessionStartTime!);
      _totalMinutesToday += duration.inMinutes;
      _sessionStartTime = null;
      notifyListeners();
    }
  }

  void updateSessionTime() {
    if (_sessionStartTime != null) {
      final duration = DateTime.now().difference(_sessionStartTime!);
      final currentMinutes = duration.inMinutes;
      if (currentMinutes > 0) {
        notifyListeners();
      }
    }
  }

  int getCurrentSessionMinutes() {
    if (_sessionStartTime == null) return _totalMinutesToday;
    final duration = DateTime.now().difference(_sessionStartTime!);
    return _totalMinutesToday + duration.inMinutes;
  }
}
