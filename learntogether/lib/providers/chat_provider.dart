import 'package:flutter/material.dart';
import 'package:learntogether/models/chat_message.dart';

class ChatProvider extends ChangeNotifier {
  final Map<String, List<ChatMessage>> _conversations = {};
  final Map<String, bool> _typingStatus = {};
  String? _currentChatId;

  List<ChatMessage> get currentChatMessages {
    if (_currentChatId == null) return [];
    return _conversations[_currentChatId] ?? [];
  }

  List<ChatMessage> getMessages(String chatId) {
    if (!_conversations.containsKey(chatId)) {
      _loadMockMessages(chatId);
    }
    return _conversations[chatId] ?? [];
  }

  void loadMessages(String chatId) {
    _currentChatId = chatId;
    if (!_conversations.containsKey(chatId)) {
      _loadMockMessages(chatId);
    }
    notifyListeners();
  }

  bool isTyping(String chatId) {
    return _typingStatus[chatId] ?? false;
  }

  void _loadMockMessages(String chatId) {
    final now = DateTime.now();
    _conversations[chatId] = [
      ChatMessage(
        id: 'm1',
        senderId: 'other',
        senderName: 'Sarah Lee',
        senderAvatar: '👩',
        content: 'Hey! How are you doing?',
        type: MessageType.text,
        timestamp: now.subtract(const Duration(hours: 2)),
        isSentByMe: false,
        isRead: true,
      ),
      ChatMessage(
        id: 'm2',
        senderId: 'me',
        senderName: 'Me',
        senderAvatar: '👤',
        content: "I'm good! Just studying for the exam.",
        type: MessageType.text,
        timestamp: now.subtract(const Duration(hours: 1, minutes: 55)),
        isSentByMe: true,
        isRead: true,
      ),
      ChatMessage(
        id: 'm3',
        senderId: 'other',
        senderName: 'Sarah Lee',
        senderAvatar: '👩',
        content: 'Same here! Want to study together?',
        type: MessageType.text,
        timestamp: now.subtract(const Duration(hours: 1, minutes: 50)),
        isSentByMe: false,
        isRead: true,
      ),
      ChatMessage(
        id: 'm4',
        senderId: 'me',
        senderName: 'Me',
        senderAvatar: '👤',
        content: 'Sure! That would be great.',
        type: MessageType.text,
        timestamp: now.subtract(const Duration(hours: 1, minutes: 45)),
        isSentByMe: true,
        isRead: true,
      ),
    ];
    notifyListeners();
  }

  void sendMessage({
    required String chatId,
    required String content,
    required MessageType type,
    String? mediaUrl,
    int? voiceDuration,
  }) {
    if (!_conversations.containsKey(chatId)) {
      _conversations[chatId] = [];
    }

    final message = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'me',
      senderName: 'Me',
      senderAvatar: '👤',
      content: content,
      type: type,
      timestamp: DateTime.now(),
      isSentByMe: true,
      isRead: false,
      mediaUrl: mediaUrl,
      voiceDuration: voiceDuration,
    );

    _conversations[chatId]!.add(message);
    notifyListeners();

    // Simulate response after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      _simulateResponse(chatId);
    });
  }

  void _simulateResponse(String chatId) {
    final responses = [
      'That sounds great!',
      'I agree with you.',
      'Let me think about it.',
      'Thanks for sharing!',
      'Interesting point!',
    ];

    final message = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'other',
      senderName: 'Sarah Lee',
      senderAvatar: '👩',
      content: responses[DateTime.now().second % responses.length],
      type: MessageType.text,
      timestamp: DateTime.now(),
      isSentByMe: false,
      isRead: false,
    );

    _conversations[chatId]?.add(message);
    notifyListeners();
  }

  void setTyping(String chatId, bool isTyping) {
    _typingStatus[chatId] = isTyping;
    notifyListeners();
  }

  void markAsRead(String chatId) {
    if (_conversations.containsKey(chatId)) {
      _conversations[chatId] = _conversations[chatId]!
          .map((msg) => msg.copyWith(isRead: true))
          .toList();
      notifyListeners();
    }
  }

  void clearChat(String chatId) {
    if (_conversations.containsKey(chatId)) {
      _conversations[chatId] = [];
      notifyListeners();
    }
  }

  void deleteMessage(String chatId, String messageId) {
    if (_conversations.containsKey(chatId)) {
      _conversations[chatId]!.removeWhere((msg) => msg.id == messageId);
      notifyListeners();
    }
  }
}
