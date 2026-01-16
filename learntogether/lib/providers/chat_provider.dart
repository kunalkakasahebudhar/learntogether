import 'dart:io';
import 'package:flutter/material.dart';
import 'package:learntogether/models/chat_message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';

class ChatProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  List<ChatMessage> _currentMessages = [];
  String? _currentChatId;
  bool _isGroup = false;

  List<ChatMessage> get currentChatMessages => _currentMessages;

  void loadMessages(String chatId, {bool isGroup = false}) {
    _currentChatId = chatId;
    _isGroup = isGroup;
    _listenToMessages(chatId, isGroup);
  }

  void _listenToMessages(String chatId, bool isGroup) {
    final collection = isGroup ? 'groups' : 'chats';
    _db
        .collection(collection)
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
          _currentMessages = snapshot.docs.map((doc) {
            final data = doc.data();
            final uid = _auth.currentUser?.uid;
            return ChatMessage(
              id: doc.id,
              senderId: data['senderId'] ?? '',
              senderName: data['senderName'] ?? 'User',
              senderAvatar: data['senderAvatar'] ?? '👨‍🎓',
              content: data['content'] ?? '',
              type: _parseMessageType(data['type']),
              timestamp:
                  (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
              isSentByMe: data['senderId'] == uid,
              mediaUrl: data['mediaUrl'],
              voiceDuration: data['voiceDuration'],
            );
          }).toList();
          notifyListeners();
        });
  }

  MessageType _parseMessageType(String? type) {
    switch (type) {
      case 'image':
        return MessageType.image;
      case 'voice':
        return MessageType.voice;
      case 'file':
        return MessageType.file;
      default:
        return MessageType.text;
    }
  }

  String _messageTypeToString(MessageType type) {
    return type.toString().split('.').last;
  }

  Future<void> sendMessage({
    required String chatId,
    required String content,
    required MessageType type,
    String? mediaUrl,
    int? voiceDuration,
    bool isGroup = false,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final collection = isGroup ? 'groups' : 'chats';
    final userDoc = await _db.collection('users').doc(uid).get();
    final userData = userDoc.data() ?? {};

    await _db.collection(collection).doc(chatId).collection('messages').add({
      'senderId': uid,
      'senderName': userData['name'] ?? 'User',
      'senderAvatar': userData['avatar'] ?? '👨‍🎓',
      'content': content,
      'type': _messageTypeToString(type),
      'mediaUrl': mediaUrl,
      'voiceDuration': voiceDuration,
      'timestamp': FieldValue.serverTimestamp(),
    });

    await _db.collection(collection).doc(chatId).update({
      'lastMessage': type == MessageType.text
          ? content
          : 'Shared a ${_messageTypeToString(type)}',
      'lastMessageTimestamp': FieldValue.serverTimestamp(),
      if (isGroup) 'lastMessageSender': userData['name'] ?? 'User',
    });
  }

  Future<void> sendFile(String chatId, bool isGroup) async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final fileName = result.files.single.name;
      final extension = result.files.single.extension?.toLowerCase();

      final type =
          (extension == 'jpg' || extension == 'png' || extension == 'jpeg')
          ? MessageType.image
          : MessageType.file;

      final ref = _storage.ref().child(
        'chats/$chatId/${DateTime.now().millisecondsSinceEpoch}_$fileName',
      );

      final uploadTask = await ref.putFile(file);
      final url = await uploadTask.ref.getDownloadURL();

      await sendMessage(
        chatId: chatId,
        content: fileName,
        type: type,
        mediaUrl: url,
        isGroup: isGroup,
      );
    }
  }

  // Placeholder methods for UI compatibility
  void setTyping(String chatId, bool isTyping) {}
  void markAsRead(String chatId) {}
  void clearChat(String chatId) {}
  void deleteMessage(String chatId, String messageId) {
    final collection = _isGroup ? 'groups' : 'chats';
    _db
        .collection(collection)
        .doc(_currentChatId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }
}
