import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class AgoraService {
  static const String appId = "a9c18de733494af790d1969ae7348345";
  static const String tempToken = "007eJxTYGgsXTq1d9s5vnMn43PZHi7dcMNq7pncuH/P2YTeyQsra9grMCRaJhtapKSaGxubWJokpplbGqQYWppZJgJFTCyMTUy/iRzJbAhkZLDr9GdghEIQn5khMyWbgQEASp0elQ==";

  // Non-singleton: each call screen gets its own instance
  AgoraService();

  RtcEngine? _engine;
  bool _isInitialized = false;

  RtcEngine get engine => _engine!;
  bool get isInitialized => _isInitialized;

  // Web doesn't support agora_rtc_engine native engine
  bool get isWebPlatform => kIsWeb;

  Future<void> initAgora({bool isVideo = false}) async {
    if (_isInitialized) {
      // Already initialized, just re-register handlers
      return;
    }
    if (kIsWeb) {
      _isInitialized = true;
      debugPrint("⚠️ Agora: running in web mode (no native engine)");
      return;
    }

    await Permission.microphone.request();
    if (isVideo) await Permission.camera.request();

    _engine = createAgoraRtcEngine();
    await _engine!.initialize(RtcEngineContext(
      appId: appId,
      channelProfile: ChannelProfileType.channelProfileCommunication,
    ));

    if (isVideo) {
      await _engine!.enableVideo();
    } else {
      await _engine!.disableVideo();
      await _engine!.enableAudio();
    }

    _isInitialized = true;
    debugPrint("✅ Agora initialized");
  }

  void registerEventHandler(RtcEngineEventHandler handler) {
    if (kIsWeb || _engine == null) return;
    _engine!.registerEventHandler(handler);
  }

  Future<void> joinChannel(String channelName, int uid, {bool isVideo = false}) async {
    if (kIsWeb || _engine == null) return;
    await _engine!.joinChannel(
      token: tempToken,
      channelId: channelName,
      uid: uid,
      options: ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        channelProfile: ChannelProfileType.channelProfileCommunication,
        publishMicrophoneTrack: true,
        autoSubscribeAudio: true,
        publishCameraTrack: isVideo,
        autoSubscribeVideo: isVideo,
      ),
    );
  }

  Future<void> startPreview() async {
    if (kIsWeb || _engine == null) return;
    await _engine!.startPreview();
  }

  Future<void> leaveChannel() async {
    if (kIsWeb || _engine == null) return;
    await _engine?.leaveChannel();
  }

  Future<void> toggleLocalVideo(bool enabled) async {
    if (kIsWeb || _engine == null) return;
    await _engine?.muteLocalVideoStream(!enabled);
  }

  Future<void> toggleLocalAudio(bool enabled) async {
    if (kIsWeb || _engine == null) return;
    await _engine?.muteLocalAudioStream(!enabled);
  }

  Future<void> toggleSpeakerphone(bool enabled) async {
    if (kIsWeb || _engine == null) return;
    await _engine?.setEnableSpeakerphone(enabled);
  }

  Future<void> switchCamera() async {
    if (kIsWeb || _engine == null) return;
    await _engine?.switchCamera();
  }

  Future<void> dispose() async {
    if (!kIsWeb && _engine != null) {
      await _engine?.leaveChannel();
      await _engine?.release();
      _engine = null;
    }
    _isInitialized = false;
    debugPrint('🔴 Agora disposed');
  }
}
