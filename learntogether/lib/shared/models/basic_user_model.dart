// Basic user model
class BasicUserModel {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;

  BasicUserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
  });

  factory BasicUserModel.fromJson(Map<String, dynamic> json) {
    return BasicUserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'avatarUrl': avatarUrl};
  }
}
