import 'package:flutter/material.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FocusSession {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final int durationInMinutes;

  FocusSession({
    this.id = '',
    required this.startTime,
    required this.endTime,
    required this.durationInMinutes,
  });

  Map<String, dynamic> toJson() => {
    'startTime': Timestamp.fromDate(startTime),
    'endTime': Timestamp.fromDate(endTime),
    'durationInMinutes': durationInMinutes,
  };

  factory FocusSession.fromJson(Map<String, dynamic> json, String id) =>
      FocusSession(
        id: id,
        startTime: (json['startTime'] as Timestamp).toDate(),
        endTime: (json['endTime'] as Timestamp).toDate(),
        durationInMinutes: json['durationInMinutes'],
      );
}

class FocusProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Timer? _timer;
  int _secondsElapsed = 0;
  bool _isActive = false;
  DateTime? _sessionStartTime;

  List<FocusSession> _history = [];

  int get secondsElapsed => _secondsElapsed;
  bool get isActive => _isActive;
  List<FocusSession> get history => _history;

  String get formattedTime {
    int minutes = _secondsElapsed ~/ 60;
    int seconds = _secondsElapsed % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  FocusProvider() {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        _listenToHistory(user.uid);
      } else {
        _history = [];
        notifyListeners();
      }
    });
  }

  void _listenToHistory(String uid) {
    _db
        .collection('users')
        .doc(uid)
        .collection('focus_sessions')
        .orderBy('startTime', descending: true)
        .limit(20)
        .snapshots()
        .listen((snapshot) {
          _history = snapshot.docs
              .map((doc) => FocusSession.fromJson(doc.data(), doc.id))
              .toList();
          notifyListeners();
        });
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

  Future<void> stopTimer() async {
    if (!_isActive) return;

    _isActive = false;
    _timer?.cancel();

    if (_sessionStartTime != null) {
      final endTime = DateTime.now();
      final duration = _secondsElapsed ~/ 60;

      await _saveSessionToFirestore(_sessionStartTime!, endTime, duration);
    }

    _secondsElapsed = 0;
    _sessionStartTime = null;
    notifyListeners();
  }

  Future<void> _saveSessionToFirestore(
    DateTime start,
    DateTime end,
    int duration,
  ) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final session = FocusSession(
      startTime: start,
      endTime: end,
      durationInMinutes: duration,
    );

    await _db
        .collection('users')
        .doc(uid)
        .collection('focus_sessions')
        .add(session.toJson());

    // Also update general stats
    final todayStr = "${start.year}-${start.month}-${start.day}";
    final dailyRef = _db
        .collection('users')
        .doc(uid)
        .collection('daily_stats')
        .doc(todayStr);

    await _db.runTransaction((transaction) async {
      transaction.update(_db.collection('users').doc(uid), {
        'totalMinutes': FieldValue.increment(duration),
        'sessionsCount': FieldValue.increment(1),
      });

      final dailySnap = await transaction.get(dailyRef);
      if (!dailySnap.exists) {
        transaction.set(dailyRef, {
          'minutes': duration,
          'date': Timestamp.fromDate(
            DateTime(start.year, start.month, start.day),
          ),
        });
      } else {
        transaction.update(dailyRef, {
          'minutes': FieldValue.increment(duration),
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
