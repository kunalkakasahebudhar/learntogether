import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class AgoraService {
  static const String appId = "4140d787d28740f5ae3ee839cb38feb3";
  static const String appCertificate = "a72a90c1b841486c85aeea3db9cdc928";
  // Temporary token - in production, generate tokens server-side
  static const String tempToken = "007eJxTYDinoeU1wyW+3ze8417i5qnb/816GNh8L+PeBQavEm0B/T8KDCaGJgYp5hbmKUYW5iYGaaaJqcapqRhbGlslJxhZpqUnG/1cczmwIZGTYdnIpMyMDBIL4zAyZKdkMDABrriDv";

  static final AgoraService _instance = AgoraService._internal();
  factory AgoraService() => _instance;
  AgoraService._internal();

  RtcEngine? _engine;
  bool _isInitialized = false;

  RtcEngine get engine => _engine!;
  bool get isInitialized => _isInitialized;

  // Web doesn't support agora_rtc_engine native engine
  bool get isWebPlatform => kIsWeb;

  Future<void> initAgora({bool isVideo = false}) async {
    if (_isInitialized) return;
    if (kIsWeb) {
      // On web, Agora RTC engine is not supported via Flutter plugin.
      // The call UI still works via Firestore signaling.
      _isInitialized = true;
      debugPrint("⚠️ Agora: running in web mode (no native engine)");
      return;
    }

    await Permission.microphone.request();
    if (isVideo) await Permission.camera.request();

    _engine = createAgoraRtcEngine();
    await _engine!.initialize(const RtcEngineContext(appId: appId));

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

  Future<void> joinChannel(String channelName, int uid) async {
    if (kIsWeb || _engine == null) return;
    await _engine!.joinChannel(
      token: '', // Empty token - requires App Certificate to be disabled in Agora Console
      channelId: channelName,
      uid: uid,
      options: const ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        channelProfile: ChannelProfileType.channelProfileCommunication,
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
  }
}
