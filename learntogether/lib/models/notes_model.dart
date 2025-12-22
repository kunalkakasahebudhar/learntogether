class NotesModel {
  final String? id;
  final String title;
  final String subject;
  final List<String> tags;
  final NotesVisibility visibility;
  final String? filePath;
  final String? fileUrl;
  final String fileType;
  final int? fileSize;
  final DateTime? uploadedAt;
  final String? uploadedBy;

  NotesModel({
    this.id,
    required this.title,
    required this.subject,
    required this.tags,
    required this.visibility,
    this.filePath,
    this.fileUrl,
    required this.fileType,
    this.fileSize,
    this.uploadedAt,
    this.uploadedBy,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'tags': tags,
      'visibility': visibility.toString().split('.').last,
      'filePath': filePath,
      'fileUrl': fileUrl,
      'fileType': fileType,
      'fileSize': fileSize,
      'uploadedAt': uploadedAt?.toIso8601String(),
      'uploadedBy': uploadedBy,
    };
  }

  factory NotesModel.fromJson(Map<String, dynamic> json) {
    return NotesModel(
      id: json['id'],
      title: json['title'],
      subject: json['subject'],
      tags: List<String>.from(json['tags'] ?? []),
      visibility: NotesVisibility.values.firstWhere(
        (e) => e.toString().split('.').last == json['visibility'],
        orElse: () => NotesVisibility.private,
      ),
      filePath: json['filePath'],
      fileUrl: json['fileUrl'],
      fileType: json['fileType'],
      fileSize: json['fileSize'],
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.parse(json['uploadedAt'])
          : null,
      uploadedBy: json['uploadedBy'],
    );
  }

  NotesModel copyWith({
    String? id,
    String? title,
    String? subject,
    List<String>? tags,
    NotesVisibility? visibility,
    String? filePath,
    String? fileUrl,
    String? fileType,
    int? fileSize,
    DateTime? uploadedAt,
    String? uploadedBy,
  }) {
    return NotesModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      tags: tags ?? this.tags,
      visibility: visibility ?? this.visibility,
      filePath: filePath ?? this.filePath,
      fileUrl: fileUrl ?? this.fileUrl,
      fileType: fileType ?? this.fileType,
      fileSize: fileSize ?? this.fileSize,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      uploadedBy: uploadedBy ?? this.uploadedBy,
    );
  }
}

enum NotesVisibility { public, roomOnly, private }
