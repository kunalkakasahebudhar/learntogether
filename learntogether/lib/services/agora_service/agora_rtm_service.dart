import 'package:flutter/foundation.dart';
import 'package:learntogether/services/agora_service/agora_service.dart';

class AgoraRtmService {
  static const String appId = AgoraService.appId;

  static final AgoraRtmService _instance = AgoraRtmService._internal();
  factory AgoraRtmService() => _instance;
  AgoraRtmService._internal();

  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> initRtm(String userId) async {
    if (_isInitialized) return;
    _isInitialized = true;
    debugPrint("⚠️ Agora RTM temporarily disabled");
  }

  Future<void> sendMessageToPeer(String peerId, String message) async {
    debugPrint('⚠️ Agora RTM feature coming soon');
  }

  Future<void> logout() async {
    _isInitialized = false;
  }
}
