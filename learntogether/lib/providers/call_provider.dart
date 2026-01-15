import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum CallStatus { dialing, ringing, connected, ended, missed }

class CallModel {
  final String id;
  final String callerId;
  final String callerName;
  final String callerAvatar;
  final String receiverId;
  final String receiverName;
  final String receiverAvatar;
  final String channelId;
  final bool isVideo;
  final String status;
  final DateTime timestamp;

  CallModel({
    required this.id,
    required this.callerId,
    required this.callerName,
    required this.callerAvatar,
    required this.receiverId,
    required this.receiverName,
    required this.receiverAvatar,
    required this.channelId,
    required this.isVideo,
    required this.status,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'callerId': callerId,
      'callerName': callerName,
      'callerAvatar': callerAvatar,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'receiverAvatar': receiverAvatar,
      'channelId': channelId,
      'isVideo': isVideo,
      'status': status,
      'timestamp': timestamp,
    };
  }

  factory CallModel.fromMap(Map<String, dynamic> map) {
    return CallModel(
      id: map['id'] ?? '',
      callerId: map['callerId'] ?? '',
      callerName: map['callerName'] ?? '',
      callerAvatar: map['callerAvatar'] ?? '',
      receiverId: map['receiverId'] ?? '',
      receiverName: map['receiverName'] ?? '',
      receiverAvatar: map['receiverAvatar'] ?? '',
      channelId: map['channelId'] ?? '',
      isVideo: map['isVideo'] ?? false,
      status: map['status'] ?? 'dialing',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
    );
  }
}

class CallProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CallModel? _currentCall;
  CallModel? get currentCall => _currentCall;

  CallProvider() {
    _listenToCalls();
  }

  void _listenToCalls() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _db
        .collection('calls')
        .where('receiverId', isEqualTo: uid)
        .where('status', whereIn: ['dialing', 'ringing'])
        .snapshots()
        .listen((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            _currentCall = CallModel.fromMap(snapshot.docs.first.data());
          } else {
            _currentCall = null;
          }
          notifyListeners();
        });
  }

  Future<void> makeCall({
    required String receiverId,
    required String receiverName,
    required String receiverAvatar,
    required bool isVideo,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final callerDoc = await _db.collection('users').doc(user.uid).get();
    final callerData = callerDoc.data() ?? {};

    final callId = _db.collection('calls').doc().id;
    final channelId = 'call_${user.uid}_$receiverId';

    final call = CallModel(
      id: callId,
      callerId: user.uid,
      callerName: callerData['name'] ?? 'Student',
      callerAvatar: callerData['avatar'] ?? '👨‍🎓',
      receiverId: receiverId,
      receiverName: receiverName,
      receiverAvatar: receiverAvatar,
      channelId: channelId,
      isVideo: isVideo,
      status: 'dialing',
      timestamp: DateTime.now(),
    );

    await _db.collection('calls').doc(callId).set(call.toMap());
    _currentCall = call;
    notifyListeners();
  }

  Future<void> answerCall(String callId) async {
    await _db.collection('calls').doc(callId).update({'status': 'connected'});
  }

  Future<void> endCall(String callId) async {
    await _db.collection('calls').doc(callId).update({'status': 'ended'});
    _currentCall = null;
    notifyListeners();
  }

  Future<void> rejectCall(String callId) async {
    await _db.collection('calls').doc(callId).update({'status': 'missed'});
    _currentCall = null;
    notifyListeners();
  }

  Stream<CallModel?> listenToCallStatus(String callId) {
    return _db.collection('calls').doc(callId).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return CallModel.fromMap(doc.data()!);
      }
      return null;
    });
  }
}
