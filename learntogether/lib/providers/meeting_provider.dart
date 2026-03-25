import 'package:flutter/material.dart';
import 'package:learntogether/models/meeting_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MeetingProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Meeting> _meetings = [];
  bool _isUpcomingSelected = true;
  final bool _isLoading = false;

  List<Meeting> get meetings => _meetings;
  bool get isUpcomingSelected => _isUpcomingSelected;
  bool get isLoading => _isLoading;

  MeetingProvider() {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        _listenToMeetings(user.uid);
      } else {
        _meetings = [];
        notifyListeners();
      }
    });
  }

  void _listenToMeetings(String uid) {
    _db
        .collection('meetings')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) {
          _meetings = snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return Meeting.fromJson(data);
          }).toList();
          notifyListeners();
        });
  }

  Future<void> addMeeting(Meeting meeting) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      final json = meeting.toJson();
      json['userId'] = uid;
      await _db.collection('meetings').add(json);
    } catch (e) {
      debugPrint("Error adding meeting: $e");
    }
  }

  Future<void> updateMeeting(Meeting updatedMeeting) async {
    try {
      await _db
          .collection('meetings')
          .doc(updatedMeeting.id)
          .update(updatedMeeting.toJson());
    } catch (e) {
      debugPrint("Error updating meeting: $e");
    }
  }

  Future<void> deleteMeeting(String meetingId) async {
    try {
      await _db.collection('meetings').doc(meetingId).delete();
    } catch (e) {
      debugPrint("Error deleting meeting: $e");
    }
  }

  void setUpcomingSelected(bool value) {
    _isUpcomingSelected = value;
    notifyListeners();
  }

  Future<void> toggleGoalCompletion(String goalId) async {
    final index = _meetings.indexWhere((m) => m.id == goalId);
    if (index != -1) {
      final goal = _meetings[index];
      await _db.collection('meetings').doc(goalId).update({
        'isCompleted': !goal.isCompleted,
      });
    }
  }

  List<Meeting> getTodayGoals() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _meetings.where((m) {
      final meetingDate = DateTime(m.date.year, m.date.month, m.date.day);
      return meetingDate == today;
    }).toList();
  }

  double getTodayCompletionPercentage() {
    final todayGoals = getTodayGoals();
    if (todayGoals.isEmpty) return 0.0;

    final completedCount = todayGoals.where((g) => g.isCompleted).length;
    return completedCount / todayGoals.length;
  }
}
