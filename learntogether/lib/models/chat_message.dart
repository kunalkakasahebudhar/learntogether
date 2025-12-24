import 'package:flutter/material.dart';

enum MessageType { text, image, voice, file }

enum MessageStatus { sending, sent, delivered, read }

class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String senderAvatar;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final bool isSentByMe;
  final bool isSent;
  final bool isDelivered;
  final bool isRead;
  final String? mediaUrl;
  final int? voiceDuration; // in seconds

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderAvatar,
    required this.content,
    required this.type,
    required this.timestamp,
    required this.isSentByMe,
    this.isSent = true,
    this.isDelivered = false,
    this.isRead = false,
    this.mediaUrl,
    this.voiceDuration,
  });

  MessageStatus get status {
    if (!isSent) return MessageStatus.sending;
    if (!isDelivered) return MessageStatus.sent;
    if (!isRead) return MessageStatus.delivered;
    return MessageStatus.read;
  }

  String get timeString {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  ChatMessage copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? senderAvatar,
    String? content,
    MessageType? type,
    DateTime? timestamp,
    bool? isSentByMe,
    bool? isRead,
    String? mediaUrl,
    int? voiceDuration,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderAvatar: senderAvatar ?? this.senderAvatar,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isSentByMe: isSentByMe ?? this.isSentByMe,
      isRead: isRead ?? this.isRead,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      voiceDuration: voiceDuration ?? this.voiceDuration,
    );
  }
}
