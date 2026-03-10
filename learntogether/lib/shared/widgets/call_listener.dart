import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/call_provider.dart';
import 'package:learntogether/screens/messages/call_screen.dart';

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
            if (mounted && Navigator.canPop(context)) {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (context) => CallScreen(
                    callId: call.id,
                    callerId: call.callerId,
                    callerName: call.callerName,
                    callerAvatar: call.callerAvatar,
                    channelId: call.channelId,
                    isVideoCall: call.isVideo,
                    isIncoming: true,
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
