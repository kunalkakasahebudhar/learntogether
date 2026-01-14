class UserProfile {
  final String name;
  final String email;
  final String avatar;
  final String studyLevel;
  final List<String> interestedSubjects;
  final bool isOnline;
  final int totalMinutes;
  final int sessionsCount;
  final int streakDays;

  UserProfile({
    required this.name,
    required this.email,
    required this.avatar,
    required this.studyLevel,
    required this.interestedSubjects,
    this.isOnline = true,
    this.totalMinutes = 0,
    this.sessionsCount = 0,
    this.streakDays = 0,
  });

  UserProfile copyWith({
    String? name,
    String? email,
    String? avatar,
    String? studyLevel,
    List<String>? interestedSubjects,
    bool? isOnline,
    int? totalMinutes,
    int? sessionsCount,
    int? streakDays,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      studyLevel: studyLevel ?? this.studyLevel,
      interestedSubjects: interestedSubjects ?? this.interestedSubjects,
      isOnline: isOnline ?? this.isOnline,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      sessionsCount: sessionsCount ?? this.sessionsCount,
      streakDays: streakDays ?? this.streakDays,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'avatar': avatar,
      'studyLevel': studyLevel,
      'interestedSubjects': interestedSubjects,
      'isOnline': isOnline,
      'totalMinutes': totalMinutes,
      'sessionsCount': sessionsCount,
      'streakDays': streakDays,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name']?.toString() ?? 'Student',
      email: json['email']?.toString() ?? '',
      avatar: json['avatar']?.toString() ?? '👨‍🎓',
      studyLevel: json['studyLevel']?.toString() ?? 'Student',
      interestedSubjects: json['interestedSubjects'] != null
          ? List<String>.from(json['interestedSubjects'])
          : [],
      isOnline: json['isOnline'] is bool ? json['isOnline'] : true,
      totalMinutes: (json['totalMinutes'] as num?)?.toInt() ?? 0,
      sessionsCount: (json['sessionsCount'] as num?)?.toInt() ?? 0,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
    );
  }
}
