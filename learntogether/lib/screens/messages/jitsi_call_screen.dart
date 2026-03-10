import 'package:flutter/material.dart';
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

class _JitsiCallScreenState extends State<JitsiCallScreen> {
  final JitsiService _jitsiService = JitsiService();

  @override
  void initState() {
    super.initState();
    _joinCall();
  }

  Future<void> _joinCall() async {
    try {
      await _jitsiService.initJitsi();
      await _jitsiService.joinChannel(
        widget.channelId,
        0,
        isVideo: widget.isVideoCall,
      );
      
      if (!widget.isIncoming) {
        context.read<CallProvider>().answerCall(widget.callId);
      }
    } catch (e) {
      debugPrint('Error joining call: $e');
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.isVideoCall ? 'Video Call' : 'Voice Call',
              style: GoogleFonts.poppins(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.callerName,
              style: GoogleFonts.poppins(
                fontSize: 18,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _jitsiService.leaveChannel();
    context.read<CallProvider>().endCall(widget.callId);
    super.dispose();
  }
}
