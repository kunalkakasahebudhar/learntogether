import 'package:flutter/material.dart';
import 'package:learntogether/models/message_model.dart';
import 'package:learntogether/models/group_chat_model.dart';

class MessageProvider extends ChangeNotifier {
  List<Message> _messages = [];
  List<Message> _filteredMessages = [];
  List<GroupChat> _groupChats = [];
  List<GroupChat> _filteredGroupChats = [];
  String _searchQuery = '';
  bool _isDirectChatsSelected = true;

  List<Message> get messages =>
      _filteredMessages.isEmpty && _searchQuery.isEmpty
      ? _messages
      : _filteredMessages;

  List<GroupChat> get groupChats =>
      _filteredGroupChats.isEmpty && _searchQuery.isEmpty
      ? _groupChats
      : _filteredGroupChats;

  bool get isDirectChatsSelected => _isDirectChatsSelected;
  String get searchQuery => _searchQuery;

  MessageProvider() {
    _loadMockMessages();
    _loadMockGroupChats();
  }

  void _loadMockMessages() {
    final now = DateTime.now();
    _messages = [
      Message(
        id: '1',
        senderId: 'user1',
        senderName: 'Sarah Lee',
        senderAvatar: '👩',
        lastMessage: 'Thanks for the help!',
        timestamp: now.subtract(const Duration(minutes: 2)),
        unreadCount: 2,
        isOnline: true, // Online
      ),
      Message(
        id: '2',
        senderId: 'user2',
        senderName: 'Mike Chen',
        senderAvatar: '👨',
        lastMessage: 'Can you share the notes?',
        timestamp: now.subtract(const Duration(minutes: 15)),
        unreadCount: 0,
        isOnline: false, // Offline
      ),
      Message(
        id: '3',
        senderId: 'user3',
        senderName: 'Emma Wilson',
        senderAvatar: '👩',
        lastMessage: 'See you in the study room!',
        timestamp: now.subtract(const Duration(hours: 1)),
        unreadCount: 1,
        isOnline: false, // Offline
      ),
      Message(
        id: '4',
        senderId: 'user4',
        senderName: 'David Kim',
        senderAvatar: '👨',
        lastMessage: 'Great explanation!',
        timestamp: now.subtract(const Duration(hours: 3)),
        unreadCount: 0,
        isOnline: true, // Online
      ),
      Message(
        id: '5',
        senderId: 'user5',
        senderName: 'Lisa Park',
        senderAvatar: '👩',
        lastMessage: "Let's schedule a session",
        timestamp: now.subtract(const Duration(days: 1)),
        unreadCount: 0,
        isOnline: false, // Offline
      ),
    ];
    notifyListeners();
  }

  void _loadMockGroupChats() {
    final now = DateTime.now();
    _groupChats = [
      GroupChat(
        id: 'g1',
        name: 'Mathematics Study...',
        icon: Icons.functions,
        iconColor: const Color(0xFF6B5FFF),
        lastMessage: 'Did anyone solve qu...',
        lastMessageSender: 'John',
        timestamp: now.subtract(const Duration(minutes: 5)),
        memberCount: 24,
        unreadCount: 3,
      ),
      GroupChat(
        id: 'g2',
        name: 'Physics Discussion',
        icon: Icons.science,
        iconColor: const Color(0xFF6B5FFF),
        lastMessage: 'Check out this video',
        lastMessageSender: 'Sarah',
        timestamp: now.subtract(const Duration(minutes: 20)),
        memberCount: 18,
        unreadCount: 0,
      ),
      GroupChat(
        id: 'g3',
        name: 'Computer Science...',
        icon: Icons.computer,
        iconColor: const Color(0xFF6B5FFF),
        lastMessage: 'I found a great reso...',
        lastMessageSender: 'Mike',
        timestamp: now.subtract(const Duration(minutes: 45)),
        memberCount: 32,
        unreadCount: 3,
      ),
      GroupChat(
        id: 'g4',
        name: 'Chemistry Lab Partners',
        icon: Icons.biotech,
        iconColor: const Color(0xFF6B5FFF),
        lastMessage: 'Meeting at 3 PM',
        lastMessageSender: 'Emma',
        timestamp: now.subtract(const Duration(hours: 2)),
        memberCount: 12,
        unreadCount: 0,
      ),
    ];
    notifyListeners();
  }

  void setDirectChatsSelected(bool value) {
    _isDirectChatsSelected = value;
    notifyListeners();
  }

  void searchMessages(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredMessages = [];
      _filteredGroupChats = [];
    } else {
      _filteredMessages = _messages
          .where(
            (message) =>
                message.senderName.toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                message.lastMessage.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
      _filteredGroupChats = _groupChats
          .where(
            (group) =>
                group.name.toLowerCase().contains(query.toLowerCase()) ||
                group.lastMessage.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _filteredMessages = [];
    _filteredGroupChats = [];
    notifyListeners();
  }

  void markAsRead(String messageId) {
    final index = _messages.indexWhere((m) => m.id == messageId);
    if (index != -1) {
      _messages[index] = Message(
        id: _messages[index].id,
        senderId: _messages[index].senderId,
        senderName: _messages[index].senderName,
        senderAvatar: _messages[index].senderAvatar,
        lastMessage: _messages[index].lastMessage,
        timestamp: _messages[index].timestamp,
        unreadCount: 0,
        isOnline: _messages[index].isOnline,
      );
      notifyListeners();
    }
  }

  void addGroupChat(GroupChat group) {
    _groupChats.insert(0, group);
    notifyListeners();
  }

  void removeGroupChat(String groupId) {
    _groupChats.removeWhere((group) => group.id == groupId);
    notifyListeners();
  }

  // Create or update a direct chat
  void createOrUpdateDirectChat({
    required String chatId,
    required String senderName,
    required String senderAvatar,
    required String lastMessage,
    bool isOnline = false,
    int unreadCount = 0,
  }) {
    final existingIndex = _messages.indexWhere((m) => m.id == chatId);

    final message = Message(
      id: chatId,
      senderId: chatId,
      senderName: senderName,
      senderAvatar: senderAvatar,
      lastMessage: lastMessage,
      timestamp: DateTime.now(),
      unreadCount: unreadCount,
      isOnline: isOnline,
    );

    if (existingIndex != -1) {
      // Update existing chat
      _messages[existingIndex] = message;
      // Move to top
      final chat = _messages.removeAt(existingIndex);
      _messages.insert(0, chat);
    } else {
      // Create new chat at top
      _messages.insert(0, message);
    }

    notifyListeners();
  }

  // Mark all messages in a chat as read
  void markChatAsRead(String chatId) {
    final index = _messages.indexWhere((m) => m.id == chatId);
    if (index != -1 && _messages[index].unreadCount > 0) {
      _messages[index] = Message(
        id: _messages[index].id,
        senderId: _messages[index].senderId,
        senderName: _messages[index].senderName,
        senderAvatar: _messages[index].senderAvatar,
        lastMessage: _messages[index].lastMessage,
        timestamp: _messages[index].timestamp,
        unreadCount: 0, // Clear unread count
        isOnline: _messages[index].isOnline,
      );
      notifyListeners();
    }
  }

  // Update last message when sending
  void updateLastMessage(String chatId, String message) {
    final index = _messages.indexWhere((m) => m.id == chatId);
    if (index != -1) {
      _messages[index] = Message(
        id: _messages[index].id,
        senderId: _messages[index].senderId,
        senderName: _messages[index].senderName,
        senderAvatar: _messages[index].senderAvatar,
        lastMessage: message,
        timestamp: DateTime.now(),
        unreadCount: _messages[index].unreadCount,
        isOnline: _messages[index].isOnline,
      );
      // Move to top
      final chat = _messages.removeAt(index);
      _messages.insert(0, chat);
      notifyListeners();
    }
  }

  // Add unread count when receiving message
  void incrementUnreadCount(String chatId) {
    final index = _messages.indexWhere((m) => m.id == chatId);
    if (index != -1) {
      _messages[index] = Message(
        id: _messages[index].id,
        senderId: _messages[index].senderId,
        senderName: _messages[index].senderName,
        senderAvatar: _messages[index].senderAvatar,
        lastMessage: _messages[index].lastMessage,
        timestamp: _messages[index].timestamp,
        unreadCount: _messages[index].unreadCount + 1,
        isOnline: _messages[index].isOnline,
      );
      notifyListeners();
    }
  }

  // Mark group chat as read
  void markGroupAsRead(String groupId) {
    final index = _groupChats.indexWhere((g) => g.id == groupId);
    if (index != -1 && _groupChats[index].unreadCount > 0) {
      _groupChats[index] = GroupChat(
        id: _groupChats[index].id,
        name: _groupChats[index].name,
        icon: _groupChats[index].icon,
        iconColor: _groupChats[index].iconColor,
        lastMessage: _groupChats[index].lastMessage,
        lastMessageSender: _groupChats[index].lastMessageSender,
        timestamp: _groupChats[index].timestamp,
        memberCount: _groupChats[index].memberCount,
        unreadCount: 0, // Clear unread count
      );
      notifyListeners();
    }
  }

  // Update group last message
  void updateGroupLastMessage(String groupId, String message, String sender) {
    final index = _groupChats.indexWhere((g) => g.id == groupId);
    if (index != -1) {
      _groupChats[index] = GroupChat(
        id: _groupChats[index].id,
        name: _groupChats[index].name,
        icon: _groupChats[index].icon,
        iconColor: _groupChats[index].iconColor,
        lastMessage: message,
        lastMessageSender: sender,
        timestamp: DateTime.now(),
        memberCount: _groupChats[index].memberCount,
        unreadCount: _groupChats[index].unreadCount,
      );
      // Move to top
      final group = _groupChats.removeAt(index);
      _groupChats.insert(0, group);
      notifyListeners();
    }
  }

  // Toggle user online/offline status
  void toggleUserOnlineStatus(String userId, bool isOnline) {
    final index = _messages.indexWhere((m) => m.senderId == userId);
    if (index != -1) {
      _messages[index] = Message(
        id: _messages[index].id,
        senderId: _messages[index].senderId,
        senderName: _messages[index].senderName,
        senderAvatar: _messages[index].senderAvatar,
        lastMessage: _messages[index].lastMessage,
        timestamp: _messages[index].timestamp,
        unreadCount: _messages[index].unreadCount,
        isOnline: isOnline,
      );
      notifyListeners();
    }
  }
}
