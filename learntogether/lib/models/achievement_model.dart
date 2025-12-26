class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int requiredMonths;
  final int requiredSessions;
  final int requiredMinutes;
  final AchievementType type;
  final bool isUnlocked;
  final DateTime? unlockedDate;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.requiredMonths = 0,
    this.requiredSessions = 0,
    this.requiredMinutes = 0,
    required this.type,
    this.isUnlocked = false,
    this.unlockedDate,
  });

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    String? icon,
    int? requiredMonths,
    int? requiredSessions,
    int? requiredMinutes,
    AchievementType? type,
    bool? isUnlocked,
    DateTime? unlockedDate,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      requiredMonths: requiredMonths ?? this.requiredMonths,
      requiredSessions: requiredSessions ?? this.requiredSessions,
      requiredMinutes: requiredMinutes ?? this.requiredMinutes,
      type: type ?? this.type,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedDate: unlockedDate ?? this.unlockedDate,
    );
  }
}

enum AchievementType {
  timeBased, // Based on months of usage
  sessionBased, // Based on number of sessions
  minuteBased, // Based on total minutes studied
  special, // Special achievements
}
