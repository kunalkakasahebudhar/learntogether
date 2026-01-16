import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/call_provider.dart';
import 'package:learntogether/screens/messages/call_screen.dart';

class CallListener extends StatefulWidget {
  final Widget child;

  const CallListener({super.key, required this.child});

  @override
  State<CallListener> createState() => _CallListenerState();
}

class _CallListenerState extends State<CallListener> {
  bool _isShowingCall = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<CallProvider>(
      builder: (context, callProvider, child) {
        final call = callProvider.currentCall;

        if (call != null &&
            !_isShowingCall &&
            (call.status == 'dialing' || call.status == 'ringing')) {
          _isShowingCall = true;

          // Show call screen after frame to avoid build collision
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            await Navigator.push(
              context,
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
            );
            _isShowingCall = false;
          });
        }

        return widget.child;
      },
    );
  }
}
