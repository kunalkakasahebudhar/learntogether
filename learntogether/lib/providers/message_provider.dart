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
          final Map<String, Message> uniqueChats = {};

          for (var doc in snapshot.docs) {
            final data = doc.data();
            final List<dynamic> participants = data['participants'] ?? [];

            String peerId = participants.firstWhere(
              (p) => p != uid,
              orElse: () => uid,
            );

            final message = Message(
              id: doc.id,
              senderId: peerId,
              senderName: data['names']?[peerId] ?? 'Study Partner',
              senderAvatar: data['avatars']?[peerId] ?? '👨🎓',
              lastMessage: data['lastMessage'] ?? '',
              timestamp:
                  (data['lastMessageTimestamp'] as Timestamp?)?.toDate() ??
                  DateTime.now(),
              unreadCount: 0,
              isOnline: data['isOnline'] ?? false,
            );

            if (!uniqueChats.containsKey(peerId) ||
                message.timestamp.isAfter(uniqueChats[peerId]!.timestamp)) {
              uniqueChats[peerId] = message;
            }
          }

          _messages = uniqueChats.values.toList();
          _messages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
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

  // Returns the unique conversationId for a pair of users (sorted uid1_uid2)
  static String getConversationId(String uid1, String uid2) {
    final ids = [uid1, uid2]..sort();
    return ids.join('_');
  }

  // Ensures a conversation doc exists; creates it only if missing. Returns conversationId.
  Future<String?> ensureConversationExists({
    required String peerId,
    required String peerName,
    required String peerAvatar,
    bool isOnline = false,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final conversationId = getConversationId(uid, peerId);
    final docRef = _db.collection('chats').doc(conversationId);
    final doc = await docRef.get();

    if (!doc.exists) {
      final userDoc = await _db.collection('users').doc(uid).get();
      final userData = userDoc.data() ?? {};
      await docRef.set({
        'participants': [uid, peerId],
        'names': {uid: userData['name'] ?? 'Me', peerId: peerName},
        'avatars': {uid: userData['avatar'] ?? '👨🎓', peerId: peerAvatar},
        'lastMessage': '',
        'lastMessageTimestamp': FieldValue.serverTimestamp(),
        'isOnline': isOnline,
      });
    }
    return conversationId;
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

  Future<void> deleteConversation(String chatId) async {
    await _db.collection('chats').doc(chatId).delete();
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
