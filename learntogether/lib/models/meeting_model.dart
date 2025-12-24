class Meeting {
  final String id;
  final String title;
  final String subtitle;
  final DateTime date;
  final String time;
  final String duration;
  final int participants;
  final String hostedBy;
  final String iconColor;
  final String iconEmoji;
  final bool isCompleted;

  Meeting({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.time,
    required this.duration,
    required this.participants,
    required this.hostedBy,
    required this.iconColor,
    required this.iconEmoji,
    this.isCompleted = false,
  });

  // Get formatted date string
  String get dateString {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final meetingDate = DateTime(date.year, date.month, date.day);

    if (meetingDate == today) {
      return 'Today';
    } else if (meetingDate == tomorrow) {
      return 'Tomorrow';
    } else {
      // Format as "Dec 20"
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[date.month - 1]} ${date.day}';
    }
  }

  // Factory method to create from JSON
  factory Meeting.fromJson(Map<String, dynamic> json) {
    return Meeting(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      date: DateTime.parse(json['date'] as String),
      time: json['time'] as String,
      duration: json['duration'] as String,
      participants: json['participants'] as int,
      hostedBy: json['hostedBy'] as String,
      iconColor: json['iconColor'] as String,
      iconEmoji: json['iconEmoji'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'date': date.toIso8601String(),
      'time': time,
      'duration': duration,
      'participants': participants,
      'hostedBy': hostedBy,
      'iconColor': iconColor,
      'iconEmoji': iconEmoji,
      'isCompleted': isCompleted,
    };
  }
}
