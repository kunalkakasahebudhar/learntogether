import 'package:agora_rtm/agora_rtm.dart';
import 'package:flutter/foundation.dart';
import 'package:learntogether/services/agora_service/agora_service.dart';

class AgoraRtmService {
  static const String appId = AgoraService.appId;

  static final AgoraRtmService _instance = AgoraRtmService._internal();
  factory AgoraRtmService() => _instance;
  AgoraRtmService._internal();

  AgoraRtmClient? _client;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> initRtm(String userId) async {
    if (_isInitialized) return;

    try {
      _client = await AgoraRtmClient.createInstance(appId);

      _client?.onMessageReceived = (AgoraRtmMessage message, String peerId) {
        debugPrint("Peer message from $peerId: ${message.text}");
      };

      _client?.onConnectionStateChanged = (int state, int reason) {
        debugPrint("Connection state changed: $state, reason: $reason");
        if (state == 5) {
          _isInitialized = false;
        }
      };

      // Logging in to RTM
      // In testing mode, token can be null or empty
      await _client?.login(null, userId);

      _isInitialized = true;
      debugPrint("Agora RTM Initialized for user: $userId");
    } catch (e) {
      debugPrint("Error initializing Agora RTM: $e");
      rethrow;
    }
  }

  Future<void> sendMessageToPeer(String peerId, String message) async {
    if (!_isInitialized) {
      throw Exception("RTM not initialized. Call initRtm first.");
    }
    await _client?.sendMessageToPeer(peerId, AgoraRtmMessage.fromText(message));
  }

  Future<void> logout() async {
    await _client?.logout();
    _isInitialized = false;
  }
}
