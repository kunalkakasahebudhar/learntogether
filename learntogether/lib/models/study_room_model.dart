class StudyRoomModel {
  final String? id;
  final String name;
  final String description;
  final List<String> subjects;
  final DateTime? scheduledTime;
  final int maxParticipants;
  final RoomPrivacy privacy;
  final bool isLive;
  final int activeMembers;
  final String? roomCode;

  StudyRoomModel({
    this.id,
    required this.name,
    required this.description,
    required this.subjects,
    this.scheduledTime,
    required this.maxParticipants,
    required this.privacy,
    this.isLive = false,
    this.activeMembers = 0,
    this.roomCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'subjects': subjects,
      'scheduledTime': scheduledTime?.toIso8601String(),
      'maxParticipants': maxParticipants,
      'privacy': privacy.toString().split('.').last,
      'isLive': isLive,
      'activeMembers': activeMembers,
      'roomCode': roomCode,
    };
  }

  factory StudyRoomModel.fromJson(Map<String, dynamic> json) {
    return StudyRoomModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      subjects: List<String>.from(json['subjects'] ?? []),
      scheduledTime: json['scheduledTime'] != null
          ? DateTime.parse(json['scheduledTime'])
          : null,
      maxParticipants: json['maxParticipants'],
      privacy: RoomPrivacy.values.firstWhere(
        (e) => e.toString().split('.').last == json['privacy'],
        orElse: () => RoomPrivacy.private,
      ),
      isLive: json['isLive'] ?? false,
      activeMembers: json['activeMembers'] ?? 0,
      roomCode: json['roomCode'],
    );
  }

  StudyRoomModel copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? subjects,
    DateTime? scheduledTime,
    int? maxParticipants,
    RoomPrivacy? privacy,
    bool? isLive,
    int? activeMembers,
    String? roomCode,
  }) {
    return StudyRoomModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      subjects: subjects ?? this.subjects,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      privacy: privacy ?? this.privacy,
      isLive: isLive ?? this.isLive,
      activeMembers: activeMembers ?? this.activeMembers,
      roomCode: roomCode ?? this.roomCode,
    );
  }
}

enum RoomPrivacy { private, inviteOnly, public }
