import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class AgoraService {
  static const String appId = "402b1905c08542889b1a5d1b4c09b145";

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

    try {
      // Request permissions
      Map<Permission, PermissionStatus> statuses = await [
        Permission.microphone,
        Permission.camera,
      ].request();

      if (statuses[Permission.camera] != PermissionStatus.granted ||
          statuses[Permission.microphone] != PermissionStatus.granted) {
        throw Exception("Camera or Microphone permission not granted");
      }

      // Create the engine
      _engine = createAgoraRtcEngine();

      // Initialize the engine
      await _engine!.initialize(
        const RtcEngineContext(
          appId: appId,
          channelProfile: ChannelProfileType.channelProfileCommunication,
        ),
      );

      // Enable video
      await _engine!.enableVideo();
      await _engine!.startPreview();

      _isInitialized = true;
      debugPrint("Agora Engine Initialized Successfully");
    } catch (e) {
      debugPrint("Error initializing Agora: $e");
      rethrow;
    }
  }

  Future<void> joinChannel(String channelName, int uid) async {
    if (!_isInitialized) await initAgora();

    await _engine!.joinChannel(
      token: '', // Using empty string for Testing Mode (App ID only)
      channelId: channelName,
      uid: uid,
      options: const ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        publishCameraTrack: true,
        publishMicrophoneTrack: true,
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
      ),
    );
  }

  Future<void> leaveChannel() async {
    if (_engine != null) {
      await _engine!.leaveChannel();
      await _engine!.stopPreview();
    }
  }

  Future<void> toggleLocalVideo(bool enabled) async {
    await _engine!.muteLocalVideoStream(!enabled);
  }

  Future<void> toggleLocalAudio(bool enabled) async {
    await _engine!.muteLocalAudioStream(!enabled);
  }

  Future<void> toggleSpeakerphone(bool enabled) async {
    await _engine!.setEnableSpeakerphone(enabled);
  }

  Future<void> switchCamera() async {
    await _engine!.switchCamera();
  }

  Future<void> dispose() async {
    if (_engine != null) {
      await _engine!.release();
      _engine = null;
      _isInitialized = false;
    }
  }
}
