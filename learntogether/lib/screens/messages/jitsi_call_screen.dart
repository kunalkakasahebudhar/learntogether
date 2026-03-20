import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/call_provider.dart';
import 'package:learntogether/services/agora_service/jitsi_service.dart';

class JitsiCallScreen extends StatefulWidget {
  final String callId;
  final String callerId;
  final String callerName;
  final String callerAvatar;
  final String channelId;
  final bool isVideoCall;
  final bool isIncoming;

  const JitsiCallScreen({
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
  State<JitsiCallScreen> createState() => _JitsiCallScreenState();
}

class _JitsiCallScreenState extends State<JitsiCallScreen>
    with TickerProviderStateMixin {
  final JitsiService _jitsiService = JitsiService();
  final AudioPlayer _audioPlayer = AudioPlayer();
  StreamSubscription? _callStatusSubscription;

  late AnimationController _pulseController;
  late AnimationController _rippleController;

  bool _callAnswered = false;
  bool _isDisposed = false;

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

    _playRingtone();

    // Listen after first frame so context is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed) {
        _listenToCallStatus();
        // Outgoing call - directly join Jitsi after frame
        if (!widget.isIncoming) {
          _joinJitsi();
        }
      }
    });
  }

  Future<void> _playRingtone() async {
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(AssetSource('ringtone/calling ringtone.mp3'));
    } catch (e) {
      debugPrint('Ringtone error: $e');
    }
  }

  void _stopRingtone() {
    _audioPlayer.stop();
  }

  void _listenToCallStatus() {
    _callStatusSubscription = context
        .read<CallProvider>()
        .listenToCallStatus(widget.callId)
        .listen((call) {
          if (_isDisposed) return;
          if (call == null ||
              call.status == 'ended' ||
              call.status == 'missed') {
            _closeScreen();
          }
        });
  }

  Future<void> _joinJitsi() async {
    _stopRingtone();
    if (mounted) setState(() => _callAnswered = true);
    try {
      await _jitsiService.initJitsi();
      await _jitsiService.joinChannel(
        widget.channelId,
        0,
        isVideo: widget.isVideoCall,
      );
    } catch (e) {
      debugPrint('Jitsi join error: $e');
      _closeScreen();
    }
  }

  void _answerCall() {
    // Update Firestore status first, then join
    context.read<CallProvider>().answerCall(widget.callId);
    _joinJitsi();
  }

  void _declineCall() {
    _stopRingtone();
    _callStatusSubscription?.cancel();
    context.read<CallProvider>().rejectCall(widget.callId);
    _closeScreen();
  }

  void _hangUp() {
    _stopRingtone();
    _callStatusSubscription?.cancel();
    context.read<CallProvider>().endCall(widget.callId);
    HapticFeedback.mediumImpact();
    _closeScreen();
  }

  // Safe screen close - avoids calling context after dispose
  void _closeScreen() {
    if (_isDisposed) return;
    _stopRingtone();
    _jitsiService.leaveChannel();
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _isDisposed = true;
    _stopRingtone();
    _audioPlayer.dispose();
    _callStatusSubscription?.cancel();
    _pulseController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent accidental back press without ending call
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _hangUp();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6B5FFF), Color(0xFF4CAF50)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(height: 60),
                _buildCallerInfo(),
                _buildControls(),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCallerInfo() {
    return Column(
      children: [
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
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) => Transform.scale(
              scale: 1.0 + (_pulseController.value * 0.08),
              child: child,
            ),
            child: Container(
              width: 140,
              height: 140,
              decoration: const BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  widget.callerAvatar,
                  style: const TextStyle(fontSize: 70),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 40),
        Text(
          widget.callerName,
          style: GoogleFonts.poppins(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _getStatusText(),
          style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
        ),
      ],
    );
  }

  String _getStatusText() {
    if (!widget.isIncoming) return 'Calling...';
    if (!_callAnswered) {
      return 'Incoming ${widget.isVideoCall ? 'video' : 'voice'} call...';
    }
    return 'Connecting...';
  }

  Widget _buildRipple(double delay) {
    return AnimatedBuilder(
      animation: _rippleController,
      builder: (context, child) {
        final value = (_rippleController.value + delay) % 1.0;
        return Container(
          width: 140 + (value * 100),
          height: 140 + (value * 100),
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
    if (widget.isIncoming && !_callAnswered) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 60),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildButton(
              icon: Icons.call_end,
              label: 'Decline',
              color: Colors.red,
              onTap: _declineCall,
            ),
            _buildButton(
              icon: Icons.call,
              label: 'Accept',
              color: const Color(0xFF4CAF50),
              onTap: _answerCall,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildButton(
            icon: Icons.call_end,
            label: 'End Call',
            color: Colors.red,
            onTap: _hangUp,
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
