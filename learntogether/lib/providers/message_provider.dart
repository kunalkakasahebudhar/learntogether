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
  final bool _isLoading = false;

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
  String get currentUserId => _auth.currentUser?.uid ?? '';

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
        .listen((snapshot) async {
          final Map<String, Message> uniqueChats = {};

          for (var doc in snapshot.docs) {
            final data = doc.data();
            final List<dynamic> participants = data['participants'] ?? [];

            String peerId = participants.firstWhere(
              (p) => p != uid,
              orElse: () => uid,
            );

            if (peerId == uid) continue;

            // Count unread messages sent by peer
            int unreadCount = 0;
            try {
              final unreadSnap = await _db
                  .collection('chats')
                  .doc(doc.id)
                  .collection('messages')
                  .where('senderId', isEqualTo: peerId)
                  .where('isRead', isEqualTo: false)
                  .get();
              unreadCount = unreadSnap.docs.length;
            } catch (_) {}

            final message = Message(
              id: doc.id,
              senderId: peerId,
              senderName: data['names']?[peerId] ?? 'Study Partner',
              senderAvatar: data['avatars']?[peerId] ?? '👨🎓',
              lastMessage: data['lastMessage'] ?? '',
              timestamp:
                  (data['lastMessageTimestamp'] as Timestamp?)?.toDate() ??
                  DateTime.now(),
              unreadCount: unreadCount,
              isOnline: data['isOnline'] ?? false,
            );

            final existing = uniqueChats[peerId];
            final isSortedId = doc.id == ([uid, peerId]..sort()).join('_');
            if (existing == null || isSortedId) {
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
        .listen((snapshot) async {
          final List<GroupChat> groups = [];
          for (var doc in snapshot.docs) {
            final data = doc.data();

            // Count unread messages not sent by current user
            int unreadCount = 0;
            try {
              final unreadSnap = await _db
                  .collection('groups')
                  .doc(doc.id)
                  .collection('messages')
                  .where('isRead', isEqualTo: false)
                  .get();
              unreadCount = unreadSnap.docs
                  .where((m) => m.data()['senderId'] != uid)
                  .length;
            } catch (_) {}

            groups.add(GroupChat(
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
              unreadCount: unreadCount,
            ));
          }
          _groupChats = groups;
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

  void markGroupAsRead(String groupId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    // Immediately clear badge in UI
    final index = _groupChats.indexWhere((g) => g.id == groupId);
    if (index != -1) {
      _groupChats[index] = GroupChat(
        id: _groupChats[index].id,
        name: _groupChats[index].name,
        icon: _groupChats[index].icon,
        iconColor: _groupChats[index].iconColor,
        lastMessage: _groupChats[index].lastMessage,
        lastMessageSender: _groupChats[index].lastMessageSender,
        timestamp: _groupChats[index].timestamp,
        memberCount: _groupChats[index].memberCount,
        unreadCount: 0,
      );
      notifyListeners();
    }

    // Update Firestore
    final messages = await _db
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .where('isRead', isEqualTo: false)
        .get();

    if (messages.docs.isEmpty) return;
    final batch = _db.batch();
    for (var doc in messages.docs) {
      if (doc.data()['senderId'] != uid) {
        batch.update(doc.reference, {'isRead': true});
      }
    }
    await batch.commit();
  }
  void markChatAsRead(String chatId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    // Immediately clear badge in UI
    final index = _messages.indexWhere((m) => m.id == chatId);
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

    // Update Firestore
    final messages = await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('isRead', isEqualTo: false)
        .get();

    if (messages.docs.isEmpty) return;

    final batch = _db.batch();
    for (var doc in messages.docs) {
      if (doc.data()['senderId'] != uid) {
        batch.update(doc.reference, {'isRead': true});
      }
    }
    await batch.commit();
  }
  void updateGroupLastMessage(String groupId, String message, String sender) {}

  void createOrUpdateDirectChat({
    required String chatId,
    required String senderName,
    required String senderAvatar,
    required String lastMessage,
    bool isOnline = false,
    int unreadCount = 0,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final List<String> ids = [uid, chatId];
    ids.sort();
    final combinedChatId = ids.join('_');

    final docRef = _db.collection('chats').doc(combinedChatId);
    final doc = await docRef.get();

    final userDoc = await _db.collection('users').doc(uid).get();
    final userData = userDoc.data() ?? {};

    if (!doc.exists) {
      await docRef.set({
        'participants': [uid, chatId],
        'names': {uid: userData['name'] ?? 'Me', chatId: senderName},
        'avatars': {uid: userData['avatar'] ?? '👨🎓', chatId: senderAvatar},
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
