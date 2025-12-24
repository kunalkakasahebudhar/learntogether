class Contact {
  final String id;
  final String name;
  final String avatar;
  final String phoneNumber;
  final String email;
  final bool isOnline;
  final String? lastSeen;
  final String? about;

  Contact({
    required this.id,
    required this.name,
    required this.avatar,
    required this.phoneNumber,
    required this.email,
    this.isOnline = false,
    this.lastSeen,
    this.about,
  });

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'] as String,
      name: json['name'] as String,
      avatar: json['avatar'] as String,
      phoneNumber: json['phoneNumber'] as String,
      email: json['email'] as String,
      isOnline: json['isOnline'] as bool? ?? false,
      lastSeen: json['lastSeen'] as String?,
      about: json['about'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar': avatar,
      'phoneNumber': phoneNumber,
      'email': email,
      'isOnline': isOnline,
      'lastSeen': lastSeen,
      'about': about,
    };
  }
}
