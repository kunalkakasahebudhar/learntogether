import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/call_provider.dart';
import 'package:learntogether/screens/messages/jitsi_call_screen.dart';
import 'package:learntogether/app.dart';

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
            navigatorKey.currentState?.push(
              MaterialPageRoute(
                builder: (context) => JitsiCallScreen(
                  callId: call.id,
                  callerId: call.callerId,
                  callerName: call.callerName,
                  callerAvatar: call.callerAvatar,
                  channelId: call.channelId,
                  isVideoCall: call.isVideo,
                  isIncoming: true,
                ),
              ),
            ).then((_) {
              if (mounted) setState(() => _lastCallId = null);
            });
          });
        }

        return const SizedBox.shrink();
      },
    );
  }
}
