import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class AgoraService {
  static const String appId = "bcb022f292364221bfaadb0259b32e07";

  static final AgoraService _instance = AgoraService._internal();
  factory AgoraService() => _instance;
  AgoraService._internal();

  RtcEngine? _engine;
  bool _isInitialized = false;

  RtcEngine get engine {
    if (_engine == null) {
      throw Exception("Agora Engine not initialized. Call initAgora() first.");
    }
    return _engine!;
  }

  bool get isInitialized => _isInitialized;

  Future<void> initAgora() async {
    if (_isInitialized) return;
    _isInitialized = true;
    debugPrint("⚠️ Voice/Video calls temporarily disabled");
  }

  Future<void> joinChannel(String channelName, int uid) async {
    debugPrint('⚠️ Voice/Video calls feature coming soon');
    throw Exception('Voice/Video calls temporarily unavailable');
  }

  Future<void> leaveChannel() async {
    debugPrint('⚠️ Call feature disabled');
  }

  Future<void> toggleLocalVideo(bool enabled) async {
    debugPrint('⚠️ Call feature disabled');
  }

  Future<void> toggleLocalAudio(bool enabled) async {
    debugPrint('⚠️ Call feature disabled');
  }

  Future<void> toggleSpeakerphone(bool enabled) async {
    debugPrint('⚠️ Call feature disabled');
  }

  Future<void> switchCamera() async {
    debugPrint('⚠️ Call feature disabled');
  }

  Future<void> dispose() async {
    _isInitialized = false;
  }
}
