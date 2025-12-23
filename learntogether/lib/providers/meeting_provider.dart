import 'package:flutter/material.dart';
import 'package:learntogether/models/meeting_model.dart';

class MeetingProvider extends ChangeNotifier {
  List<Meeting> _meetings = [];
  bool _isUpcomingSelected = true;

  List<Meeting> get meetings => _isUpcomingSelected
      ? _meetings
            .where(
              (m) => m.date.isAfter(
                DateTime.now().subtract(const Duration(days: 1)),
              ),
            )
            .toList()
      : _meetings;

  bool get isUpcomingSelected => _isUpcomingSelected;

  MeetingProvider() {
    _loadMockMeetings();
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
}
