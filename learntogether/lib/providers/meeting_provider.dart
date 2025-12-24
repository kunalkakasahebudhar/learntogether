import 'package:flutter/material.dart';
import 'package:learntogether/models/meeting_model.dart';

class MeetingProvider extends ChangeNotifier {
  List<Meeting> _meetings = [];
  bool _isUpcomingSelected = true;

  List<Meeting> get meetings => _meetings;

  bool get isUpcomingSelected => _isUpcomingSelected;

  MeetingProvider() {
    _loadMockMeetings();
  }

  void addMeeting(Meeting meeting) {
    _meetings.add(meeting);
    notifyListeners();
  }

  void updateMeeting(Meeting updatedMeeting) {
    final index = _meetings.indexWhere((m) => m.id == updatedMeeting.id);
    if (index != -1) {
      _meetings[index] = updatedMeeting;
      notifyListeners();
    }
  }

  void deleteMeeting(String meetingId) {
    _meetings.removeWhere((m) => m.id == meetingId);
    notifyListeners();
  }

  void _loadMockMeetings() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _meetings = [
      Meeting(
        id: 'm1',
        title: 'Physics',
        subtitle: 'Study Group',
        date: today,
        time: '4:00 PM',
        duration: '1 hour',
        participants: 12,
        hostedBy: 'Sarah Lee',
        iconColor: 'blue',
        iconEmoji: '📹',
      ),
      Meeting(
        id: 'm2',
        title: 'Math',
        subtitle: 'Problem Solving',
        date: today.add(const Duration(days: 1)),
        time: '10:00 AM',
        duration: '1.5 hours',
        participants: 8,
        hostedBy: 'Mike Chen',
        iconColor: 'purple',
        iconEmoji: '📹',
      ),
      Meeting(
        id: 'm3',
        title: 'Chemistry',
        subtitle: 'Lab Review',
        date: today.add(const Duration(days: 2)),
        time: '3:00 PM',
        duration: '45 min',
        participants: 15,
        hostedBy: 'Emma Wilson',
        iconColor: 'green',
        iconEmoji: '📹',
      ),
    ];
    notifyListeners();
  }

  void setUpcomingSelected(bool value) {
    _isUpcomingSelected = value;
    notifyListeners();
  }

  void setReminder(String meetingId) {
    // TODO: Implement reminder functionality
    notifyListeners();
  }

  void joinMeeting(String meetingId) {
    // TODO: Implement join meeting functionality
    notifyListeners();
  }

  void toggleGoalCompletion(String goalId) {
    final index = _meetings.indexWhere((m) => m.id == goalId);
    if (index != -1) {
      final goal = _meetings[index];
      _meetings[index] = Meeting(
        id: goal.id,
        title: goal.title,
        subtitle: goal.subtitle,
        date: goal.date,
        time: goal.time,
        duration: goal.duration,
        participants: goal.participants,
        hostedBy: goal.hostedBy,
        iconColor: goal.iconColor,
        iconEmoji: goal.iconEmoji,
        isCompleted: !goal.isCompleted,
      );
      notifyListeners();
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
