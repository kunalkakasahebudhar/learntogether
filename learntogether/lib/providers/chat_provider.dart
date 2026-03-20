import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:learntogether/models/chat_message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:record/record.dart';
import 'package:image_picker/image_picker.dart';

class ChatProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  List<ChatMessage> _currentMessages = [];
  String? _currentChatId;
  bool _isGroup = false;
  bool _isUploading = false;
  final AudioRecorder _recorder = AudioRecorder();
  StreamSubscription? _messagesSubscription;

  List<ChatMessage> get currentChatMessages => _currentMessages;
  bool get isUploading => _isUploading;

  void loadMessages(String chatId, {bool isGroup = false}) {
    if (_currentChatId == chatId && _messagesSubscription != null) return;
    _currentChatId = chatId;
    _isGroup = isGroup;
    _messagesSubscription?.cancel();
    _currentMessages = [];
    _listenToMessages(chatId, isGroup);
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    super.dispose();
  }

  void _listenToMessages(String chatId, bool isGroup) {
    final collection = isGroup ? 'groups' : 'chats';
    _messagesSubscription = _db
        .collection(collection)
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .listen((snapshot) {
          _currentMessages = snapshot.docs.map((doc) {
            final data = doc.data();
            final uid = _auth.currentUser?.uid;
            return ChatMessage(
              id: doc.id,
              senderId: data['senderId'] ?? '',
              senderName: data['senderName'] ?? 'User',
              senderAvatar: data['senderAvatar'] ?? '👨🎓',
              content: data['content'] ?? '',
              type: _parseMessageType(data['type']),
              timestamp:
                  (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
              isSentByMe: data['senderId'] == uid,
              isRead: data['isRead'] ?? false,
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

  // Upload file to Firebase Storage using putFile (reliable) or putData fallback
  Future<String?> _uploadToStorage({
    required String chatId,
    required String fileName,
    required String folder,
    required String mimeType,
    String? filePath,
    Uint8List? bytes,
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return null;

      final path =
          'chats/$chatId/$folder/${DateTime.now().millisecondsSinceEpoch}_$fileName';
      final ref = _storage.ref().child(path);
      final metadata = SettableMetadata(contentType: mimeType);

      UploadTask uploadTask;
      if (filePath != null) {
        uploadTask = ref.putFile(File(filePath), metadata);
      } else if (bytes != null) {
        uploadTask = ref.putData(bytes, metadata);
      } else {
        return null;
      }

      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();
      debugPrint('✅ Uploaded to Storage: $url');
      return url;
    } catch (e) {
      debugPrint('❌ Storage upload error: $e');
      return null;
    }
  }

  // Only used for group chats — direct chats are created via ensureConversationExists
  Future<void> _ensureChatExists(String chatId, bool isGroup) async {
    if (!isGroup) return;
    await _db.collection('groups').doc(chatId).set({
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessage': '',
      'lastMessageTimestamp': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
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

    await _ensureChatExists(chatId, isGroup);

    final collection = isGroup ? 'groups' : 'chats';
    final userDoc = await _db.collection('users').doc(uid).get();
    final userData = userDoc.data() ?? {};

    final lastMsg = type == MessageType.text
        ? content
        : 'Shared a ${_messageTypeToString(type)}';

    final batch = _db.batch();

    final msgRef = _db
        .collection(collection)
        .doc(chatId)
        .collection('messages')
        .doc();

    batch.set(msgRef, {
      'senderId': uid,
      'senderName': userData['name'] ?? 'User',
      'senderAvatar': userData['avatar'] ?? '👨🎓',
      'content': content,
      'type': _messageTypeToString(type),
      'mediaUrl': mediaUrl,
      'voiceDuration': voiceDuration,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    final chatRef = _db.collection(collection).doc(chatId);
    batch.set(chatRef, {
      'lastMessage': lastMsg,
      'lastMessageTimestamp': FieldValue.serverTimestamp(),
      if (isGroup) 'lastMessageSender': userData['name'] ?? 'User',
    }, SetOptions(merge: true));

    await batch.commit();
    debugPrint('✅ Message sent: type=${_messageTypeToString(type)} mediaUrl=$mediaUrl');
  }

  Future<void> sendImageFromGallery(String chatId, bool isGroup) async {
    try {
      final XFile? picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );
      if (picked == null) return;

      _isUploading = true;
      notifyListeners();

      final fileName = picked.name.isNotEmpty ? picked.name : 'image.jpg';
      final url = await _uploadToStorage(
        chatId: chatId,
        fileName: fileName,
        folder: 'images',
        mimeType: 'image/jpeg',
        filePath: picked.path,
      );

      if (url != null) {
        await sendMessage(
          chatId: chatId,
          content: 'Photo',
          type: MessageType.image,
          mediaUrl: url,
          isGroup: isGroup,
        );
        debugPrint('✅ Gallery image sent');
      }
    } catch (e) {
      debugPrint('❌ Gallery error: $e');
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  Future<void> sendImageFromCamera(String chatId, bool isGroup) async {
    try {
      final XFile? photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      );
      if (photo == null) return;

      _isUploading = true;
      notifyListeners();

      final url = await _uploadToStorage(
        chatId: chatId,
        fileName: 'camera_${DateTime.now().millisecondsSinceEpoch}.jpg',
        folder: 'images',
        mimeType: 'image/jpeg',
        filePath: photo.path,
      );

      if (url != null) {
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
      debugPrint('❌ Camera error: $e');
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  Future<void> sendFile(String chatId, bool isGroup) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'xls', 'xlsx', 'ppt', 'pptx'],
      );

      if (result == null || result.files.single.path == null) return;

      final file = result.files.single;
      final sizeKB = File(file.path!).lengthSync() / 1024;

      if (sizeKB > 5120) {
        debugPrint('⚠️ File too large (${sizeKB.toStringAsFixed(0)}KB). Max 5MB');
        return;
      }

      _isUploading = true;
      notifyListeners();

      final mimeType = _getMimeType(file.extension ?? 'pdf');
      final url = await _uploadToStorage(
        chatId: chatId,
        fileName: file.name,
        folder: 'documents',
        mimeType: mimeType,
        filePath: file.path,
      );

      if (url != null) {
        await sendMessage(
          chatId: chatId,
          content: file.name,
          type: MessageType.file,
          mediaUrl: url,
          isGroup: isGroup,
        );
        debugPrint('✅ Document sent (${sizeKB.toStringAsFixed(0)}KB)');
      }
    } catch (e) {
      debugPrint('❌ File error: $e');
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  String _getMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'xls':
        return 'application/vnd.ms-excel';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'ppt':
        return 'application/vnd.ms-powerpoint';
      case 'pptx':
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      case 'txt':
        return 'text/plain';
      default:
        return 'application/octet-stream';
    }
  }

  void setTyping(String chatId, bool isTyping) {}

  void markAsRead(String chatId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final collection = _isGroup ? 'groups' : 'chats';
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
      if (doc.data()['senderId'] != uid) {
        batch.update(doc.reference, {'isRead': true});
        hasUpdates = true;
      }
    }

    if (hasUpdates) await batch.commit();
  }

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

  Future<void> startRecording() async {
    try {
      if (await _recorder.hasPermission()) {
        final path =
            '${Directory.systemTemp.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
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
      if (path == null) return;

      _isUploading = true;
      notifyListeners();

      final sizeKB = File(path).lengthSync() / 1024;
      final duration = (sizeKB / 16).round();

      final url = await _uploadToStorage(
        chatId: chatId,
        fileName: 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
        folder: 'voice',
        mimeType: 'audio/m4a',
        filePath: path,
      );

      if (url != null) {
        await sendMessage(
          chatId: chatId,
          content: 'Voice message',
          type: MessageType.voice,
          mediaUrl: url,
          voiceDuration: duration > 0 ? duration : 1,
          isGroup: isGroup,
        );
        debugPrint('✅ Voice sent ($duration sec)');
      }
    } catch (e) {
      debugPrint('❌ Voice error: $e');
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }
}
