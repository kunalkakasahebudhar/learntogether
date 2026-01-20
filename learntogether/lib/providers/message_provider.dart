import 'dart:async';
import 'package:flutter/material.dart';
import 'package:learntogether/models/message_model.dart';
import 'package:learntogether/models/group_chat_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MessageProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Message> _messages = [];
  List<Message> _filteredMessages = [];
  List<GroupChat> _groupChats = [];
  List<GroupChat> _filteredGroupChats = [];
  String _searchQuery = '';
  bool _isDirectChatsSelected = true;
  bool _isLoading = false;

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
  bool get isLoading => _isLoading;

  StreamSubscription? _chatSubscription;
  StreamSubscription? _groupSubscription;

  MessageProvider() {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _auth.authStateChanges().listen((user) {
      // Cancel previous subscriptions if they exist
      _chatSubscription?.cancel();
      _groupSubscription?.cancel();

      if (user != null) {
        _listenToChats(user.uid);
        _listenToGroupChats();
      } else {
        _messages = [];
        _groupChats = [];
        _chatSubscription = null;
        _groupSubscription = null;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _chatSubscription?.cancel();
    _groupSubscription?.cancel();
    super.dispose();
  }

  void _listenToChats(String uid) {
    _chatSubscription = _db
        .collection('chats')
        .where('participants', arrayContains: uid)
        .snapshots()
        .listen((snapshot) {
          // Use a Map to track unique chats by peer ID to strictly avoid duplicates
          final Map<String, Message> uniqueChats = {};

          for (var doc in snapshot.docs) {
            final data = doc.data();
            final List<dynamic> participants = data['participants'] ?? [];

            // Identify the peer ID (it's the one that is NOT the current user)
            String peerId = 'unknown';
            if (participants.isNotEmpty) {
              try {
                peerId = participants.firstWhere(
                  (p) => p != uid,
                  orElse: () {
                    // If it's a self-chat (only one participant being me), return me
                    return uid;
                  },
                );
              } catch (e) {
                peerId = 'unknown';
              }
            }

            if (peerId == 'unknown') continue;

            final message = Message(
              id: doc.id,
              senderId: peerId,
              senderName: data['names']?[peerId] ?? 'Study Partner',
              senderAvatar: data['avatars']?[peerId] ?? '👨‍🎓',
              lastMessage: data['lastMessage'] ?? '',
              timestamp:
                  (data['lastMessageTimestamp'] as Timestamp?)?.toDate() ??
                  DateTime.now(),
              unreadCount: 0,
              isOnline: data['isOnline'] ?? false,
            );

            // De-duplicate logic: keep the one with the most recent timestamp
            // or the one that follows the standard combined ID format (uid1_uid2)
            final bool isStandardId = doc.id.contains('_');
            final currentBest = uniqueChats[peerId];

            if (currentBest == null ||
                message.timestamp.isAfter(currentBest.timestamp) ||
                (isStandardId && !currentBest.id.contains('_'))) {
              uniqueChats[peerId] = message;
            }
          }

          _messages = uniqueChats.values.toList();
          _messages.sort((a, b) => b.timestamp.compareTo(a.timestamp));

          debugPrint(
            "📨 Home Stream: Loaded ${_messages.length} unique direct chats",
          );
          notifyListeners();
        });
  }

  void _listenToGroupChats() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _groupSubscription = _db
        .collection('groups')
        .where('members', arrayContains: uid)
        .snapshots()
        .listen((snapshot) {
          _groupChats = snapshot.docs.map((doc) {
            final data = doc.data();
            return GroupChat(
              id: doc.id,
              name: data['name'] ?? 'Group',
              icon: Icons.groups,
              iconColor: const Color(0xFF6B5FFF),
              lastMessage: data['lastMessage'] ?? '',
              lastMessageSender: data['lastMessageSender'] ?? '',
              timestamp:
                  (data['lastMessageTimestamp'] as Timestamp?)?.toDate() ??
                  DateTime.now(),
              memberCount: (data['members'] as List?)?.length ?? 0,
              unreadCount: 0,
            );
          }).toList();
          _groupChats.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          notifyListeners();
        });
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
            (m) =>
                m.senderName.toLowerCase().contains(query.toLowerCase()) ||
                m.lastMessage.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
      _filteredGroupChats = _groupChats
          .where(
            (g) =>
                g.name.toLowerCase().contains(query.toLowerCase()) ||
                g.lastMessage.toLowerCase().contains(query.toLowerCase()),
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

  Future<void> sendMessage(String chatId, String text, bool isGroup) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final collection = isGroup ? 'groups' : 'chats';
    await _db.collection(collection).doc(chatId).collection('messages').add({
      'senderId': uid,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });

    await _db.collection(collection).doc(chatId).update({
      'lastMessage': text,
      'lastMessageTimestamp': FieldValue.serverTimestamp(),
      if (isGroup)
        'lastMessageSender': _auth.currentUser?.displayName ?? 'User',
    });
  }

  void markGroupAsRead(String groupId) {}
  void markChatAsRead(String chatId) {}
  void updateGroupLastMessage(String groupId, String message, String sender) {}

  void createOrUpdateDirectChat({
    required String chatId, // peer's UID
    required String senderName,
    required String senderAvatar,
    required String lastMessage,
    bool isOnline = false,
    int unreadCount = 0,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    // Generate a unique chat ID for this pair
    final List<String> ids = [uid, chatId];
    ids.sort();
    final combinedChatId = ids.join('_');

    final docRef = _db.collection('chats').doc(combinedChatId);
    final doc = await docRef.get();

    // Get current user's profile to store in the chat doc
    final userDoc = await _db.collection('users').doc(uid).get();
    final userData = userDoc.data() ?? {};

    if (!doc.exists) {
      await docRef.set({
        'participants': [uid, chatId],
        'names': {uid: userData['name'] ?? 'Me', chatId: senderName},
        'avatars': {uid: userData['avatar'] ?? '👨‍🎓', chatId: senderAvatar},
        'lastMessage': lastMessage,
        'lastMessageTimestamp': FieldValue.serverTimestamp(),
        'isOnline': isOnline,
      });
    }
  }

  Future<String?> addGroupChat(String name, List<String> memberIds) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final members = [uid, ...memberIds];

    final docRef = await _db.collection('groups').add({
      'name': name,
      'creatorId': uid,
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessage': 'Group created',
      'lastMessageSender': 'System',
      'lastMessageTimestamp': FieldValue.serverTimestamp(),
      'members': members,
    });
    return docRef.id;
  }

  Future<void> addUserToGroup(String groupId, String userId) async {
    await _db.collection('groups').doc(groupId).update({
      'members': FieldValue.arrayUnion([userId]),
    });
  }

  Future<void> removeUserFromGroup(String groupId, String userId) async {
    await _db.collection('groups').doc(groupId).update({
      'members': FieldValue.arrayRemove([userId]),
    });
  }
}
