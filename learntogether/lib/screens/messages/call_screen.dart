import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/call_provider.dart';
import 'package:learntogether/services/agora_service/agora_service.dart';

enum CallState { connecting, ringing, connected, ended }

class CallScreen extends StatefulWidget {
  final String callId; // The ID of the call document in Firestore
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
  final AgoraService _agoraService = AgoraService();
  CallState _callState = CallState.connecting;
  Timer? _callTimer;
  int _callDuration = 0;
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  bool _isVideoEnabled = true;
  bool _localUserJoined = false;
  final List<int> _remoteUids = [];

  late AnimationController _pulseController;
  late AnimationController _rippleController;
  StreamSubscription? _callStatusSubscription;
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

    if (!widget.isIncoming) {
      _initCall();
    }
    _listenToCallStatus();
    _startRingingTimer();
    _playRingtone();
  }

  Future<void> _playRingtone() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(AssetSource('ringtone/calling ringtone.mp3'));
    } catch (e) {
      debugPrint("Error playing ringtone: $e");
    }
  }

  void _stopRingtone() {
    _audioPlayer.stop();
  }

  void _startRingingTimer() {
    // Disabled auto-end timer - let users manually end the call
  }

  Future<void> _initCall() async {
    try {
      await _agoraService.initAgora();

      _agoraService.engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            debugPrint('✅ Joined channel: ${connection.channelId}');
            setState(() {
              _localUserJoined = true;
              if (!widget.isIncoming) {
                _callState = CallState.ringing;
              }
            });
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            debugPrint('✅ Remote user joined: $remoteUid');
            setState(() {
              _remoteUids.add(remoteUid);
              _callState = CallState.connected;
            });
            _stopRingtone();
            _startCallTimer();
          },
          onUserOffline:
              (
                RtcConnection connection,
                int remoteUid,
                UserOfflineReasonType reason,
              ) {
                debugPrint('❌ Remote user left: $remoteUid');
                setState(() {
                  _remoteUids.remove(remoteUid);
                });
                if (_remoteUids.isEmpty) {
                  _endCall();
                }
              },
          onError: (ErrorCodeType err, String msg) {
            debugPrint('❌ Agora Error: $err - $msg');
          },
        ),
      );

      if (widget.isVideoCall) {
        await _agoraService.engine.enableVideo();
        await _agoraService.engine.startPreview();
      } else {
        await _agoraService.engine.disableVideo();
      }

      await _agoraService.joinChannel(widget.channelId, 0);
      debugPrint('📞 Joining channel: ${widget.channelId}');
    } catch (e) {
      debugPrint("❌ Agora Error: $e");
      _endCall();
    }
  }

  void _listenToCallStatus() {
    _callStatusSubscription = context
        .read<CallProvider>()
        .listenToCallStatus(widget.callId)
        .listen((call) {
          if (call == null ||
              call.status == 'ended' ||
              call.status == 'missed') {
            _endCall(updateFirestore: false);
          } else if (call.status == 'connected' &&
              _callState != CallState.connected) {
            setState(() => _callState = CallState.connected);
            _stopRingtone();
            _startCallTimer();
          }
        });
  }

  void _answerCall() async {
    context.read<CallProvider>().answerCall(widget.callId);
    setState(() => _callState = CallState.connected);
    _stopRingtone();
    _startCallTimer();
    await _initCall();
  }

  void _startCallTimer() {
    if (_callTimer != null) return;
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _callDuration++);
      }
    });
  }

  void _endCall({bool updateFirestore = true}) {
    if (updateFirestore) {
      context.read<CallProvider>().endCall(widget.callId);
    }
    _stopRingtone();
    _callStatusSubscription?.cancel();
    _callTimer?.cancel();
    _agoraService.leaveChannel();
    _agoraService.dispose();

    if (mounted) {
      setState(() => _callState = CallState.ended);
      HapticFeedback.mediumImpact();
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          Navigator.pop(context);
        }
      });
    }
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _stopRingtone();
    _audioPlayer.dispose();
    _callStatusSubscription?.cancel();
    _callTimer?.cancel();
    _pulseController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: _callState == CallState.connected && widget.isVideoCall
                      ? _buildVideoCallUI()
                      : _buildVoiceCallUI(),
                ),
                _buildControls(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    if (widget.isVideoCall && _callState == CallState.connected) {
      return const SizedBox();
    }
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6B5FFF), Color(0xFF4CAF50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_callState == CallState.connected)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _formatDuration(_callDuration),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            )
          else
            const SizedBox(),
        ],
      ),
    );
  }

  Widget _buildVoiceCallUI() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_callState == CallState.ringing ||
            _callState == CallState.connecting)
          AnimatedBuilder(
            animation: _rippleController,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  _buildRipple(0.0),
                  _buildRipple(0.3),
                  _buildRipple(0.6),
                  child!,
                ],
              );
            },
            child: _buildAvatar(),
          )
        else
          _buildAvatar(),

        const SizedBox(height: 40),

        Text(
          widget.callerName,
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          _getCallStateText(),
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoCallUI() {
    final List<int> allUids = [..._remoteUids];
    if (_localUserJoined && _isVideoEnabled) {
      allUids.add(0); // 0 is for local user
    }

    if (allUids.isEmpty) {
      return Center(
        child: Text(
          'Waiting for others...',
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 18),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(4),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: allUids.length <= 1 ? 1 : 2,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
        childAspectRatio: 0.7,
      ),
      itemCount: allUids.length,
      itemBuilder: (context, index) {
        final uid = allUids[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            color: Colors.grey[900],
            child: AgoraVideoView(
              controller: uid == 0
                  ? VideoViewController(
                      rtcEngine: _agoraService.engine,
                      canvas: const VideoCanvas(uid: 0),
                    )
                  : VideoViewController.remote(
                      rtcEngine: _agoraService.engine,
                      canvas: VideoCanvas(uid: uid),
                      connection: RtcConnection(channelId: widget.channelId),
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + (_pulseController.value * 0.1),
          child: child,
        );
      },
      child: Container(
        width: 160,
        height: 160,
        decoration: const BoxDecoration(
          color: Colors.white24,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            widget.callerAvatar,
            style: const TextStyle(fontSize: 80),
          ),
        ),
      ),
    );
  }

  Widget _buildRipple(double delay) {
    return AnimatedBuilder(
      animation: _rippleController,
      builder: (context, child) {
        final value = (_rippleController.value + delay) % 1.0;
        return Container(
          width: 160 + (value * 100),
          height: 160 + (value * 100),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 1.0 - value),
              width: 2,
            ),
          ),
        );
      },
    );
  }

  Widget _buildControls() {
    if (widget.isIncoming && _callState != CallState.connected) {
      return _buildIncomingCallControls();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (widget.isVideoCall && _callState == CallState.connected)
            _buildControlButton(
              icon: _isVideoEnabled ? Icons.videocam : Icons.videocam_off,
              label: 'Camera',
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _isVideoEnabled = !_isVideoEnabled);
                _agoraService.toggleLocalVideo(_isVideoEnabled);
              },
            ),

          _buildControlButton(
            icon: _isMuted ? Icons.mic_off : Icons.mic,
            label: 'Mute',
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _isMuted = !_isMuted);
              _agoraService.toggleLocalAudio(!_isMuted);
            },
          ),

          _buildControlButton(
            icon: _isSpeakerOn ? Icons.volume_up : Icons.volume_down,
            label: 'Speaker',
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _isSpeakerOn = !_isSpeakerOn);
              _agoraService.toggleSpeakerphone(_isSpeakerOn);
            },
          ),

          _buildControlButton(
            icon: Icons.call_end,
            label: 'End',
            color: Colors.red,
            onTap: () => _endCall(),
            isLarge: true,
          ),
        ],
      ),
    );
  }

  Widget _buildIncomingCallControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildControlButton(
            icon: Icons.call_end,
            label: 'Decline',
            color: Colors.red,
            onTap: () => _endCall(),
            isLarge: true,
          ),
          _buildControlButton(
            icon: Icons.call,
            label: 'Accept',
            color: const Color(0xFF4CAF50),
            onTap: _answerCall,
            isLarge: true,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
    bool isLarge = false,
  }) {
    final buttonColor = color ?? Colors.white.withValues(alpha: 0.3);
    final size = isLarge ? 70.0 : 60.0;
    final iconSize = isLarge ? 32.0 : 24.0;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: buttonColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: iconSize),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _getCallStateText() {
    switch (_callState) {
      case CallState.connecting:
        return 'Connecting...';
      case CallState.ringing:
        return widget.isIncoming ? 'Incoming call...' : 'Ringing...';
      case CallState.connected:
        return widget.isVideoCall ? 'Video call' : 'Voice call';
      case CallState.ended:
        return 'Call ended';
    }
  }
}
