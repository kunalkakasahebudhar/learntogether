import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

enum CallState { connecting, ringing, connected, ended }

class CallScreen extends StatefulWidget {
  final String callerId;
  final String callerName;
  final String callerAvatar;
  final bool isVideoCall;
  final bool isIncoming;

  const CallScreen({
    super.key,
    required this.callerId,
    required this.callerName,
    required this.callerAvatar,
    this.isVideoCall = false,
    this.isIncoming = false,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> with TickerProviderStateMixin {
  CallState _callState = CallState.connecting;
  Timer? _callTimer;
  int _callDuration = 0;
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  bool _isVideoEnabled = true;
  late AnimationController _pulseController;
  late AnimationController _rippleController;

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

    if (widget.isIncoming) {
      _callState = CallState.ringing;
    } else {
      _simulateCallConnection();
    }
  }

  void _simulateCallConnection() {
    setState(() => _callState = CallState.connecting);

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _callState = CallState.ringing);
      }
    });

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        _answerCall();
      }
    });
  }

  void _answerCall() {
    setState(() => _callState = CallState.connected);
    _startCallTimer();
  }

  void _startCallTimer() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _callDuration++);
      }
    });
  }

  void _endCall() {
    _callTimer?.cancel();
    setState(() => _callState = CallState.ended);

    HapticFeedback.mediumImpact();

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.pop(context);
      }
    });
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    _pulseController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: widget.isVideoCall && _callState == CallState.connected
              ? null
              : const LinearGradient(
                  colors: [Color(0xFF6B5FFF), Color(0xFF4CAF50)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          color: widget.isVideoCall && _callState == CallState.connected
              ? Colors.black
              : null,
        ),
        child: SafeArea(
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
          if (!widget.isVideoCall || _callState != CallState.connected)
            IconButton(
              icon: const Icon(Icons.minimize, color: Colors.white),
              onPressed: () {
                HapticFeedback.lightImpact();
                // Minimize to floating window
              },
            ),
        ],
      ),
    );
  }

  Widget _buildVoiceCallUI() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Animated ripple effect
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
    return Stack(
      children: [
        // Remote video (simulated)
        Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      widget.callerAvatar,
                      style: const TextStyle(fontSize: 60),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.callerName,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Local video preview (bottom right)
        if (_isVideoEnabled)
          Positioned(
            top: 20,
            right: 20,
            child: Container(
              width: 120,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  children: [
                    Container(
                      color: Colors.grey[800],
                      child: const Center(
                        child: Icon(
                          Icons.person,
                          size: 50,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'You',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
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
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: Theme.of(context).brightness == Brightness.dark
                    ? 0.4
                    : 0.2,
              ),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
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
    if (_callState == CallState.ringing && widget.isIncoming) {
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
              },
            ),

          _buildControlButton(
            icon: _isMuted ? Icons.mic_off : Icons.mic,
            label: 'Mute',
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _isMuted = !_isMuted);
            },
          ),

          _buildControlButton(
            icon: _isSpeakerOn ? Icons.volume_up : Icons.volume_down,
            label: 'Speaker',
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _isSpeakerOn = !_isSpeakerOn);
            },
          ),

          _buildControlButton(
            icon: Icons.call_end,
            label: 'End',
            color: Colors.red,
            onTap: _endCall,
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
            onTap: _endCall,
            isLarge: true,
          ),
          _buildControlButton(
            icon: Icons.call,
            label: 'Accept',
            color: const Color(0xFF4CAF50),
            onTap: () {
              HapticFeedback.mediumImpact();
              _answerCall();
            },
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
              boxShadow: [
                BoxShadow(
                  color: (color ?? Colors.white).withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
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
