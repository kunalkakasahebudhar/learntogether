import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:learntogether/models/chat_message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:record/record.dart';
import 'package:image_picker/image_picker.dart';

class ChatProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  List<ChatMessage> _currentMessages = [];
  String? _currentChatId;
  bool _isGroup = false;
  final AudioRecorder _recorder = AudioRecorder();

  List<ChatMessage> get currentChatMessages => _currentMessages;

  void loadMessages(String chatId, {bool isGroup = false}) {
    _currentChatId = chatId;
    _isGroup = isGroup;
    _listenToMessages(chatId, isGroup);
  }

  void _listenToMessages(String chatId, bool isGroup) {
    final collection = isGroup ? 'groups' : 'chats';
    final uid = _auth.currentUser?.uid;

    _db.collection(collection).doc(chatId).snapshots().listen((chatDoc) {
      final clearedAtMap = chatDoc.data()?['clearedAt'] as Map<String, dynamic>?;
      final clearedAt = uid != null
          ? (clearedAtMap?[uid] as Timestamp?)?.toDate()
          : null;

      _db
          .collection(collection)
          .doc(chatId)
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .snapshots()
          .listen((snapshot) {
            _currentMessages = snapshot.docs
                .where((doc) {
                  if (clearedAt == null) return true;
                  final ts = (doc.data()['timestamp'] as Timestamp?)?.toDate();
                  return ts != null && ts.isAfter(clearedAt);
                })
                .map((doc) {
                  final data = doc.data();
                  return ChatMessage(
                    id: doc.id,
                    senderId: data['senderId'] ?? '',
                    senderName: data['senderName'] ?? 'User',
                    senderAvatar: data['senderAvatar'] ?? '👨‍🎓',
                    content: data['content'] ?? '',
                    type: _parseMessageType(data['type']),
                    timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
                    isSentByMe: data['senderId'] == uid,
                    isRead: data['isRead'] ?? false,
                    mediaUrl: data['mediaUrl'],
                    voiceDuration: data['voiceDuration'],
                  );
                })
                .toList();
            notifyListeners();
          });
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

  Future<void> _ensureChatExists(String chatId, bool isGroup) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final collection = isGroup ? 'groups' : 'chats';
    final docRef = _db.collection(collection).doc(chatId);
    final doc = await docRef.get();

    if (!doc.exists) {
      debugPrint("🆕 Creating new chat document: $chatId");

      if (isGroup) {
        // For groups, basic structure
        await docRef.set({
          'createdAt': FieldValue.serverTimestamp(),
          'lastMessage': '',
          'lastMessageTimestamp': FieldValue.serverTimestamp(),
        });
      } else {
        // For direct chats, we need both user IDs
        final ids = chatId.split('_');
        if (ids.length == 2) {
          // Fetch user data for both participants
          final user1Doc = await _db.collection('users').doc(ids[0]).get();
          final user2Doc = await _db.collection('users').doc(ids[1]).get();

          final user1Data = user1Doc.data() ?? {};
          final user2Data = user2Doc.data() ?? {};

          await docRef.set({
            'participants': ids,
            'names': {
              ids[0]: user1Data['name'] ?? 'User',
              ids[1]: user2Data['name'] ?? 'User',
            },
            'avatars': {
              ids[0]: user1Data['avatar'] ?? '👨‍🎓',
              ids[1]: user2Data['avatar'] ?? '👨‍🎓',
            },
            'createdAt': FieldValue.serverTimestamp(),
            'lastMessage': '',
            'lastMessageTimestamp': FieldValue.serverTimestamp(),
            'isOnline': false,
          });
        }
      }
    }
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

    // Ensure chat document exists before sending
    await _ensureChatExists(chatId, isGroup);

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
      'isRead': false,
    });

    await _db.collection(collection).doc(chatId).update({
      'lastMessage': type == MessageType.text
          ? content
          : 'Shared a ${_messageTypeToString(type)}',
      'lastMessageTimestamp': FieldValue.serverTimestamp(),
      if (isGroup) 'lastMessageSender': userData['name'] ?? 'User',
    });

    debugPrint("✅ Message sent to chat: $chatId");
  }

  Future<void> sendFile(String chatId, bool isGroup) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
      );
      
      if (result == null || result.files.single.path == null) return;
      
      final file = File(result.files.single.path!);
      final bytes = await file.readAsBytes();
      final sizeKB = bytes.length / 1024;
      
      if (sizeKB > 500) {
        debugPrint('⚠️ File too large (${sizeKB.toStringAsFixed(0)}KB). Max 500KB');
        return;
      }
      
      debugPrint('📤 Uploading document...');
      final base64Doc = base64Encode(bytes);
      final dataUrl = 'data:application/pdf;base64,$base64Doc';
      
      await sendMessage(
        chatId: chatId,
        content: result.files.single.name,
        type: MessageType.file,
        mediaUrl: dataUrl,
        isGroup: isGroup,
      );
      debugPrint('✅ Document sent (${sizeKB.toStringAsFixed(0)}KB)');
    } catch (e) {
      debugPrint('❌ Error: $e');
    }
  }

  Future<void> sendImageFromGallery(String chatId, bool isGroup) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
      );
      
      if (result == null || result.files.single.path == null) return;
      
      debugPrint('📤 Uploading image...');
      final file = File(result.files.single.path!);
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await http.post(
        Uri.parse('https://api.imgbb.com/1/upload'),
        body: {
          'key': 'fa9eca36f295f593c5e0273ec0b739d4',
          'image': base64Image,
        },
      );

      final data = json.decode(response.body);
      if (data['success'] == true) {
        final url = data['data']['display_url'];
        await sendMessage(
          chatId: chatId,
          content: 'Photo',
          type: MessageType.image,
          mediaUrl: url,
          isGroup: isGroup,
        );
        debugPrint('✅ Image sent');
      }
    } catch (e) {
      debugPrint('❌ Error: $e');
    }
  }

  Future<void> sendImageFromCamera(String chatId, bool isGroup) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? photo = await picker.pickImage(source: ImageSource.camera);
      
      if (photo == null) return;
      
      debugPrint('📸 Uploading camera photo...');
      final bytes = await photo.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await http.post(
        Uri.parse('https://api.imgbb.com/1/upload'),
        body: {
          'key': 'fa9eca36f295f593c5e0273ec0b739d4',
          'image': base64Image,
        },
      );

      final data = json.decode(response.body);
      if (data['success'] == true) {
        final url = data['data']['display_url'];
        await sendMessage(
          chatId: chatId,
          content: 'Photo',
          type: MessageType.image,
          mediaUrl: url,
          isGroup: isGroup,
        );
        debugPrint('✅ Camera photo sent');
      }
    } catch (e) {
      debugPrint('❌ Error: $e');
    }
  }

  // Placeholder methods for UI compatibility
  void setTyping(String chatId, bool isTyping) {}
  void markAsRead(String chatId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final collection = _isGroup ? 'groups' : 'chats';

    // Simplified query to avoid requiring a composite index
    final messages = await _db
        .collection(collection)
        .doc(chatId)
        .collection('messages')
        .where('isRead', isEqualTo: false)
        .get();

    if (messages.docs.isEmpty) return;

    final batch = _db.batch();
    bool hasUpdates = false;

    for (var doc in messages.docs) {
      final data = doc.data();
      // Only mark messages sent by others as read
      if (data['senderId'] != uid) {
        batch.update(doc.reference, {'isRead': true});
        hasUpdates = true;
      }
    }

    if (hasUpdates) {
      await batch.commit();
    }
  }

  Future<void> clearChat(String chatId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final collection = _isGroup ? 'groups' : 'chats';
    _currentMessages = [];
    notifyListeners();
    await _db.collection(collection).doc(chatId).update({
      'clearedAt.$uid': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFriend(String chatId) async {
    final messages = await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .get();
    final batch = _db.batch();
    for (var doc in messages.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_db.collection('chats').doc(chatId));
    await batch.commit();
  }
  void deleteMessage(String chatId, String messageId) {
    final collection = _isGroup ? 'groups' : 'chats';
    _db
        .collection(collection)
        .doc(_currentChatId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  Future<void> startRecording() async {
    try {
      if (await _recorder.hasPermission()) {
        final dir = Directory.systemTemp;
        final path = '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _recorder.start(const RecordConfig(), path: path);
        debugPrint('🎤 Recording started');
      } else {
        debugPrint('❌ No mic permission');
      }
    } catch (e) {
      debugPrint('❌ Recording error: $e');
    }
  }

  Future<void> stopRecording(String chatId, bool isGroup) async {
    try {
      final path = await _recorder.stop();
      if (path == null) {
        debugPrint('❌ No recording path');
        return;
      }

      debugPrint('📤 Uploading voice: $path');
      final file = File(path);
      final bytes = await file.readAsBytes();
      final base64Audio = base64Encode(bytes);
      final sizeKB = (bytes.length / 1024).round();
      final duration = (sizeKB / 16).round(); // Rough estimate: ~16KB per second for m4a
      
      final dataUrl = 'data:audio/m4a;base64,$base64Audio';
      
      await sendMessage(
        chatId: chatId,
        content: 'Voice message',
        type: MessageType.voice,
        mediaUrl: dataUrl,
        voiceDuration: duration > 0 ? duration : 1,
        isGroup: isGroup,
      );
      debugPrint('✅ Voice sent ($duration sec)');
    } catch (e) {
      debugPrint('❌ Voice error: $e');
    }
  }
}
