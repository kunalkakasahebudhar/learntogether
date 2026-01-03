import 'package:flutter/material.dart';
import 'dart:async';

class FocusSession {
  final DateTime startTime;
  final DateTime endTime;
  final int durationInMinutes;

  FocusSession({
    required this.startTime,
    required this.endTime,
    required this.durationInMinutes,
  });

  Map<String, dynamic> toJson() => {
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
    'durationInMinutes': durationInMinutes,
  };

  factory FocusSession.fromJson(Map<String, dynamic> json) => FocusSession(
    startTime: DateTime.parse(json['startTime']),
    endTime: DateTime.parse(json['endTime']),
    durationInMinutes: json['durationInMinutes'],
  );
}

class FocusProvider extends ChangeNotifier {
  Timer? _timer;
  int _secondsElapsed = 0;
  bool _isActive = false;
  DateTime? _sessionStartTime;

  final List<FocusSession> _history = [];

  int get secondsElapsed => _secondsElapsed;
  bool get isActive => _isActive;
  List<FocusSession> get history => List.unmodifiable(_history);

  String get formattedTime {
    int minutes = _secondsElapsed ~/ 60;
    int seconds = _secondsElapsed % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void startTimer() {
    if (_isActive) return;

    _isActive = true;
    _sessionStartTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _secondsElapsed++;
      notifyListeners();
    });
    notifyListeners();
  }

  void stopTimer() {
    if (!_isActive) return;

    _isActive = false;
    _timer?.cancel();

    if (_sessionStartTime != null) {
      final session = FocusSession(
        startTime: _sessionStartTime!,
        endTime: DateTime.now(),
        durationInMinutes: _secondsElapsed ~/ 60,
      );
      _history.insert(0, session);
    }

    _secondsElapsed = 0;
    _sessionStartTime = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
