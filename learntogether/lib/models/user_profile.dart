class UserProfile {
  final String name;
  final String email;
  final String avatar;
  final String studyLevel;
  final List<String> interestedSubjects;
  final bool isOnline;

  UserProfile({
    required this.name,
    required this.email,
    required this.avatar,
    required this.studyLevel,
    required this.interestedSubjects,
    this.isOnline = true,
  });

  UserProfile copyWith({
    String? name,
    String? email,
    String? avatar,
    String? studyLevel,
    List<String>? interestedSubjects,
    bool? isOnline,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      studyLevel: studyLevel ?? this.studyLevel,
      interestedSubjects: interestedSubjects ?? this.interestedSubjects,
      isOnline: isOnline ?? this.isOnline,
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
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String,
      email: json['email'] as String,
      avatar: json['avatar'] as String,
      studyLevel: json['studyLevel'] as String,
      interestedSubjects: List<String>.from(json['interestedSubjects'] as List),
      isOnline: json['isOnline'] as bool? ?? true,
    );
  }
}
