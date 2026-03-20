import 'package:flutter/foundation.dart';
import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';

class JitsiService {
  static final JitsiService _instance = JitsiService._internal();
  factory JitsiService() => _instance;
  JitsiService._internal();

  final JitsiMeet _jitsiMeet = JitsiMeet();
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> initJitsi() async {
    if (_isInitialized) return;
    _isInitialized = true;
    debugPrint("✅ Jitsi Meet Initialized");
  }

  Future<void> joinChannel(String channelName, int uid, {bool isVideo = true}) async {
    if (!_isInitialized) await initJitsi();

    try {
      var options = JitsiMeetConferenceOptions(
        serverURL: "https://meet.jit.si",
        room: channelName,
        configOverrides: {
          "startWithAudioMuted": false,
          "startWithVideoMuted": !isVideo,
          "prejoinPageEnabled": false,
        },
        featureFlags: {
          "unsaferoomwarning.enabled": false,
          "prejoinpage.enabled": false,
          "invite.enabled": false,
          "recording.enabled": false,
          "live-streaming.enabled": false,
        },
      );

      await _jitsiMeet.join(options);
      debugPrint('✅ Joined Jitsi room: $channelName');
    } catch (e) {
      debugPrint('❌ Jitsi error: $e');
      rethrow;
    }
  }

  Future<void> leaveChannel() async {
    try {
      await _jitsiMeet.hangUp();
    } catch (e) {
      debugPrint('Error leaving: $e');
    } finally {
      _isInitialized = false; // Reset so next call can re-init
    }
  }

  Future<void> toggleLocalVideo(bool enabled) async {}
  Future<void> toggleLocalAudio(bool enabled) async {}
  Future<void> toggleSpeakerphone(bool enabled) async {}
  Future<void> switchCamera() async {}
  Future<void> dispose() async {}
}
