import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum CallStatus { dialing, ringing, connected, ended, missed }

class CallModel {
  final String id;
  final String callerId;
  final String callerName;
  final String callerAvatar;
  final String receiverId; // For 1-to-1: receiver UID, For Group: group ID
  final String receiverName;
  final String receiverAvatar;
  final String channelId;
  final bool isVideo;
  final String status;
  final DateTime timestamp;
  final bool isGroup;
  final List<String> participants;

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
    this.isGroup = false,
    this.participants = const [],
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
      'isGroup': isGroup,
      'participants': participants,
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
      isGroup: map['isGroup'] ?? false,
      participants: List<String>.from(map['participants'] ?? []),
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
    if (uid == null) {
      debugPrint('❌ CallProvider: No user logged in');
      return;
    }

    debugPrint('✅ CallProvider: Listening for calls for user: $uid');

    // Listen to calls where user is a participant but not the caller
    _db
        .collection('calls')
        .where('participants', arrayContains: uid)
        .where('status', whereIn: ['dialing', 'ringing'])
        .snapshots()
        .listen((snapshot) {
          debugPrint('📞 CallProvider: Received ${snapshot.docs.length} call(s)');
          
          if (snapshot.docs.isNotEmpty) {
            // Filter out calls where current user is the caller (they are already in the call screen)
            final incomingCalls = snapshot.docs.where((doc) {
              final data = doc.data();
              final callerId = data['callerId'];
              debugPrint('   Call from: $callerId, status: ${data['status']}, participants: ${data['participants']}');
              return callerId != uid;
            });

            if (incomingCalls.isNotEmpty) {
              _currentCall = CallModel.fromMap(incomingCalls.first.data());
              debugPrint('🔔 Incoming call detected: ${_currentCall!.callerName}');
            } else {
              _currentCall = null;
              debugPrint('   All calls are outgoing, no incoming calls');
            }
          } else {
            _currentCall = null;
            debugPrint('   No active calls');
          }
          notifyListeners();
        });
  }

  Future<void> makeCall({
    required String receiverId,
    required String receiverName,
    required String receiverAvatar,
    required bool isVideo,
    bool isGroup = false,
    List<String> participants = const [],
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final callerDoc = await _db.collection('users').doc(user.uid).get();
    final callerData = callerDoc.data() ?? {};

    final callId = _db.collection('calls').doc().id;
    final channelId = isGroup ? 'group_$receiverId' : 'idk';

    // For group: participants = all members (already includes caller)
    // For 1-to-1: participants = [caller, receiver]
    final allParticipants = isGroup
        ? participants.toSet().toList()
        : [user.uid, receiverId];

    debugPrint('📞 Making call to participants: $allParticipants');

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
      isGroup: isGroup,
      participants: allParticipants,
    );

    await _db.collection('calls').doc(callId).set(call.toMap());
    _currentCall = call;
    notifyListeners();
  }

  Future<void> answerCall(String callId) async {
    await _db.collection('calls').doc(callId).update({'status': 'connected'});
    _currentCall = null;
    notifyListeners();
  }

  Future<void> endCall(String callId) async {
    final uid = _auth.currentUser?.uid;
    final callDoc = await _db.collection('calls').doc(callId).get();
    if (callDoc.exists) {
      final callData = callDoc.data()!;
      final bool isGroup = callData['isGroup'] ?? false;
      final String callerId = callData['callerId'] ?? '';

      if (!isGroup || uid == callerId) {
        // End globally if 1-to-1 or if caller ends the group call
        await _db.collection('calls').doc(callId).update({'status': 'ended'});
      } else {
        // Just leave personally if it's a group call and not the caller
        await _db.collection('calls').doc(callId).update({
          'participants': FieldValue.arrayRemove([uid]),
        });
      }
    }
    _currentCall = null;
    notifyListeners();
  }

  Future<void> rejectCall(String callId) async {
    final uid = _auth.currentUser?.uid;
    final callDoc = await _db.collection('calls').doc(callId).get();
    if (callDoc.exists) {
      final callData = callDoc.data()!;
      final bool isGroup = callData['isGroup'] ?? false;

      if (!isGroup) {
        await _db.collection('calls').doc(callId).update({'status': 'missed'});
      } else {
        // Just remove yourself from participants so you don't see it
        await _db.collection('calls').doc(callId).update({
          'participants': FieldValue.arrayRemove([uid]),
        });
      }
    }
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
