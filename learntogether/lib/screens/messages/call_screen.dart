import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/call_provider.dart';
import 'package:learntogether/services/agora_service/agora_service.dart';

enum CallState { connecting, ringing, connected, ended }

class CallScreen extends StatefulWidget {
  final String callId;
  final String callerId;
  final String callerName;
  final String callerAvatar;
  final String channelId;
  final bool isVideoCall;
  final bool isIncoming;

  const CallScreen({
    super.key,
    required this.callId,
    required this.callerId,
    required this.callerName,
    required this.callerAvatar,
    required this.channelId,
    this.isVideoCall = false,
    this.isIncoming = false,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> with TickerProviderStateMixin {
  final AgoraService _agora = AgoraService();
  CallState _callState = CallState.connecting;
  Timer? _callTimer;
  int _callDuration = 0;
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  bool _isVideoEnabled = true;
  int? _remoteUid;
  bool _localJoined = false;
  bool _isEnding = false;

  late AnimationController _pulseController;
  late AnimationController _rippleController;
  StreamSubscription? _callStatusSub;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    // Incoming: show ringing UI immediately, wait for user to accept
    // Outgoing: start connecting immediately
    if (widget.isIncoming) {
      setState(() => _callState = CallState.ringing);
      _playRingtone();
    } else {
      _initCall();
      _playRingtone();
    }

    _listenToCallStatus();
  }

  Future<void> _playRingtone() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(AssetSource('ringtone/calling ringtone.mp3'));
    } catch (e) {
      debugPrint("Ringtone error: $e");
    }
  }

  void _stopRingtone() => _audioPlayer.stop();

  Future<void> _initCall() async {
    try {
      await _agora.initAgora(isVideo: widget.isVideoCall);

      if (!kIsWeb) {
        _agora.registerEventHandler(RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            debugPrint('✅ Joined: ${connection.channelId}');
            if (mounted) setState(() => _localJoined = true);
          },
          onUserJoined: (connection, remoteUid, elapsed) {
            debugPrint('✅ Remote joined: $remoteUid');
            if (mounted) {
              setState(() {
                _remoteUid = remoteUid;
                _callState = CallState.connected;
              });
              _stopRingtone();
              _startCallTimer();
            }
          },
          onUserOffline: (connection, remoteUid, reason) {
            debugPrint('❌ Remote left: $remoteUid');
            if (mounted) setState(() => _remoteUid = null);
            _endCall();
          },
          onError: (err, msg) => debugPrint('❌ Agora error: $err - $msg'),
        ));

        if (widget.isVideoCall) await _agora.startPreview();
        
        try {
          await _agora.joinChannel(widget.channelId, 0);
        } catch (e) {
          debugPrint('⚠️ Agora join failed (error: $e). Call will work via Firestore only.');
          // Continue - call state managed via Firestore
        }
      } else {
        // On web: Agora native engine not available.
        // Call state is managed purely via Firestore (listenToCallStatus).
        // When receiver answers → status becomes 'connected' → we update UI.
        debugPrint("📞 Web: waiting for receiver to answer via Firestore...");
      }
      
      if (mounted) setState(() => _localJoined = true);
    } catch (e) {
      debugPrint("❌ Init call error: $e");
      // Don't end call on init error — let user manually end it
      // The Firestore listener will still work
      if (mounted) setState(() => _localJoined = true);
    }
  }

  void _listenToCallStatus() {
    _callStatusSub = context
        .read<CallProvider>()
        .listenToCallStatus(widget.callId)
        .listen((call) {
      if (_isEnding) return;
      if (call == null || call.status == 'ended' || call.status == 'missed') {
        _endCall(updateFirestore: false);
      } else if (call.status == 'connected') {
        if (mounted && _callState != CallState.connected) {
          setState(() => _callState = CallState.connected);
          _stopRingtone();
          _startCallTimer();
        }
      }
    });
  }

  void _answerCall() async {
    context.read<CallProvider>().answerCall(widget.callId);
    if (mounted) setState(() => _callState = CallState.connected);
    _stopRingtone();
    _startCallTimer();
    await _initCall();
  }

  void _startCallTimer() {
    if (_callTimer != null) return;
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _callDuration++);
    });
  }

  void _endCall({bool updateFirestore = true}) {
    if (_isEnding) return;
    // Don't end if we just connected
    if (_callState == CallState.connected && updateFirestore == false) return;
    _isEnding = true;
    if (updateFirestore) context.read<CallProvider>().endCall(widget.callId);
    _stopRingtone();
    _callStatusSub?.cancel();
    _callTimer?.cancel();
    _agora.dispose();
    if (mounted) {
      setState(() => _callState = CallState.ended);
      HapticFeedback.mediumImpact();
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  String _formatDuration(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _stopRingtone();
    _audioPlayer.dispose();
    _callStatusSub?.cancel();
    _callTimer?.cancel();
    _pulseController.dispose();
    _rippleController.dispose();
    // Do NOT call _agora.dispose() here - it's called in _endCall()
    // Only dispose if not already ending
    if (!_isEnding) {
      _agora.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent accidental back button
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Remote video full screen (mobile only)
            if (!kIsWeb && widget.isVideoCall && _callState == CallState.connected && _remoteUid != null)
              _buildRemoteVideo()
            else
              _buildGradientBackground(),

            // Local video PiP (mobile only)
            if (!kIsWeb && widget.isVideoCall && _localJoined && _isVideoEnabled)
              Positioned(top: 60, right: 16, child: _buildLocalVideo()),

            SafeArea(
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(child: _buildCenterUI()),
                  _buildControls(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradientBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }

  Widget _buildRemoteVideo() {
    return SizedBox.expand(
      child: AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: _agora.engine,
          canvas: VideoCanvas(uid: _remoteUid!),
          connection: RtcConnection(channelId: widget.channelId),
        ),
      ),
    );
  }

  Widget _buildLocalVideo() {
    return Container(
      width: 100,
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: AgoraVideoView(
          controller: VideoViewController(
            rtcEngine: _agora.engine,
            canvas: const VideoCanvas(uid: 0),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          if (_callState == CallState.connected)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.circle, color: Color(0xFF4CAF50), size: 8),
                  const SizedBox(width: 6),
                  Text(
                    _formatDuration(_callDuration),
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          if (kIsWeb && _callState == CallState.connected)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
                ),
                child: Text(
                  'Audio only on web',
                  style: GoogleFonts.poppins(fontSize: 11, color: Colors.orange),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCenterUI() {
    if (_callState == CallState.ended) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.call_end, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            Text('Call Ended', style: GoogleFonts.poppins(fontSize: 22, color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Avatar with ripple when ringing/connecting
        AnimatedBuilder(
          animation: _rippleController,
          builder: (context, child) {
            if (_callState == CallState.ringing || _callState == CallState.connecting) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  _buildRipple(0.0),
                  _buildRipple(0.33),
                  _buildRipple(0.66),
                  child!,
                ],
              );
            }
            return child!;
          },
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) => Transform.scale(
              scale: 1.0 + (_pulseController.value * 0.05),
              child: child,
            ),
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
              ),
              child: Center(
                child: Text(widget.callerAvatar, style: const TextStyle(fontSize: 64)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          widget.callerName,
          style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(
          _callStateText(),
          style: GoogleFonts.poppins(fontSize: 15, color: Colors.white70),
        ),
        if (kIsWeb && _callState == CallState.connected) ...[
          const SizedBox(height: 16),
          Text(
            'Use mobile app for full audio/video',
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.white38),
          ),
        ],
      ],
    );
  }

  Widget _buildRipple(double delay) {
    return AnimatedBuilder(
      animation: _rippleController,
      builder: (context, _) {
        final v = (_rippleController.value + delay) % 1.0;
        return Container(
          width: 140 + (v * 120),
          height: 140 + (v * 120),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: (1.0 - v) * 0.4),
              width: 1.5,
            ),
          ),
        );
      },
    );
  }

  Widget _buildControls() {
    // Incoming ringing — show accept/decline
    if (_callState == CallState.ringing && widget.isIncoming) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 60),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _callBtn(Icons.call_end, Colors.red, 'Decline', () => _endCall()),
            _callBtn(Icons.call, const Color(0xFF4CAF50), 'Accept', _answerCall),
          ],
        ),
      );
    }

    // Active call controls
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (widget.isVideoCall && !kIsWeb)
            _controlBtn(
              icon: _isVideoEnabled ? Icons.videocam : Icons.videocam_off,
              label: 'Camera',
              active: _isVideoEnabled,
              onTap: () {
                setState(() => _isVideoEnabled = !_isVideoEnabled);
                _agora.toggleLocalVideo(_isVideoEnabled);
              },
            ),
          _controlBtn(
            icon: _isMuted ? Icons.mic_off : Icons.mic,
            label: _isMuted ? 'Unmute' : 'Mute',
            active: !_isMuted,
            onTap: () {
              setState(() => _isMuted = !_isMuted);
              _agora.toggleLocalAudio(!_isMuted);
            },
          ),
          if (!kIsWeb)
            _controlBtn(
              icon: _isSpeakerOn ? Icons.volume_up : Icons.volume_down,
              label: 'Speaker',
              active: _isSpeakerOn,
              onTap: () {
                setState(() => _isSpeakerOn = !_isSpeakerOn);
                _agora.toggleSpeakerphone(_isSpeakerOn);
              },
            ),
          _callBtn(Icons.call_end, Colors.red, 'End', () => _endCall()),
        ],
      ),
    );
  }

  Widget _callBtn(IconData icon, Color color, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _controlBtn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = true,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: active
                  ? Colors.white.withValues(alpha: 0.2)
                  : Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
              border: Border.all(
                color: active ? Colors.transparent : Colors.white.withValues(alpha: 0.3),
              ),
            ),
            child: Icon(icon, color: active ? Colors.white : Colors.white54, size: 26),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70)),
        ],
      ),
    );
  }

  String _callStateText() {
    switch (_callState) {
      case CallState.connecting:
        return 'Connecting...';
      case CallState.ringing:
        return widget.isIncoming ? 'Incoming ${widget.isVideoCall ? "video" : "voice"} call...' : 'Ringing...';
      case CallState.connected:
        return widget.isVideoCall ? 'Video call' : 'Voice call';
      case CallState.ended:
        return 'Call ended';
    }
  }
}
