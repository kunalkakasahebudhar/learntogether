import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/call_provider.dart';
import 'package:learntogether/screens/messages/jitsi_call_screen.dart';

class CallListener extends StatefulWidget {
  const CallListener({super.key});

  @override
  State<CallListener> createState() => _CallListenerState();
}

class _CallListenerState extends State<CallListener> {
  String? _lastCallId;

  @override
  Widget build(BuildContext context) {
    return Consumer<CallProvider>(
      builder: (context, callProvider, child) {
        final call = callProvider.currentCall;

        if (call != null &&
            call.id != _lastCallId &&
            (call.status == 'dialing' || call.status == 'ringing')) {
          _lastCallId = call.id;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (context) => IncomingCallScreen(
                    callId: call.id,
                    callerId: call.callerId,
                    callerName: call.callerName,
                    callerAvatar: call.callerAvatar,
                    channelId: call.channelId,
                    isVideoCall: call.isVideo,
                  ),
                ),
              ).then((_) => _lastCallId = null);
            }
          });
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class IncomingCallScreen extends StatelessWidget {
  final String callId;
  final String callerId;
  final String callerName;
  final String callerAvatar;
  final String channelId;
  final bool isVideoCall;

  const IncomingCallScreen({
    super.key,
    required this.callId,
    required this.callerId,
    required this.callerName,
    required this.callerAvatar,
    required this.channelId,
    required this.isVideoCall,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(height: 60),
            Column(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: const BoxDecoration(
                    color: Colors.white24,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(callerAvatar, style: const TextStyle(fontSize: 60)),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  callerName,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isVideoCall ? 'Incoming video call...' : 'Incoming voice call...',
                  style: const TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 60),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () {
                      context.read<CallProvider>().rejectCall(callId);
                      Navigator.pop(context);
                    },
                    child: Column(
                      children: [
                        Container(
                          width: 70,
                          height: 70,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.call_end, color: Colors.white, size: 32),
                        ),
                        const SizedBox(height: 8),
                        const Text('Decline', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      context.read<CallProvider>().answerCall(callId);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => JitsiCallScreen(
                            callId: callId,
                            callerId: callerId,
                            callerName: callerName,
                            callerAvatar: callerAvatar,
                            channelId: channelId,
                            isVideoCall: isVideoCall,
                            isIncoming: true,
                          ),
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        Container(
                          width: 70,
                          height: 70,
                          decoration: const BoxDecoration(
                            color: Color(0xFF4CAF50),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.call, color: Colors.white, size: 32),
                        ),
                        const SizedBox(height: 8),
                        const Text('Accept', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
