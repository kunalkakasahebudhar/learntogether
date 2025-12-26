import 'package:flutter/material.dart';

class GroupChat {
  final String id;
  final String name;
  final IconData icon;
  final Color iconColor;
  final String lastMessage;
  final String lastMessageSender;
  final DateTime timestamp;
  final int memberCount;
  final int unreadCount;

  GroupChat({
    required this.id,
    required this.name,
    required this.icon,
    required this.iconColor,
    required this.lastMessage,
    required this.lastMessageSender,
    required this.timestamp,
    required this.memberCount,
    this.unreadCount = 0,
  });

  // Get time ago string
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return '1d ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  // Factory method to create from JSON
  factory GroupChat.fromJson(Map<String, dynamic> json) {
    return GroupChat(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: IconData(json['iconCode'] as int, fontFamily: 'MaterialIcons'),
      iconColor: Color(json['iconColor'] as int),
      lastMessage: json['lastMessage'] as String,
      lastMessageSender: json['lastMessageSender'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      memberCount: json['memberCount'] as int,
      unreadCount: json['unreadCount'] as int? ?? 0,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconCode': icon.codePoint,
      'iconColor':
          (iconColor.a * 255).round() << 24 |
          (iconColor.r * 255).round() << 16 |
          (iconColor.g * 255).round() << 8 |
          (iconColor.b * 255).round(),
      'lastMessage': lastMessage,
      'lastMessageSender': lastMessageSender,
      'timestamp': timestamp.toIso8601String(),
      'memberCount': memberCount,
      'unreadCount': unreadCount,
    };
  }
}
