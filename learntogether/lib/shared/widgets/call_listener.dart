import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  bool _isShowingCall = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<CallProvider>(
      builder: (context, callProvider, child) {
        final call = callProvider.currentCall;

        if (call != null) {
          debugPrint('📱 CallListener: currentCall = ${call.callerName}, status = ${call.status}, lastCallId = $_lastCallId, isShowing = $_isShowingCall');
        }

        final currentUid = FirebaseAuth.instance.currentUser?.uid;

        if (call != null &&
            call.id != _lastCallId &&
            !_isShowingCall &&
            call.callerId != currentUid &&
            (call.status == 'dialing' || call.status == 'ringing')) {
          _lastCallId = call.id;
          _isShowingCall = true;

          debugPrint('🚀 CallListener: Showing incoming call screen for ${call.callerName}');

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            // Use rootNavigator: true to always push on top of everything
            Navigator.of(context, rootNavigator: true)
                .push(
                  MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (_) => CallScreen(
                      callId: call.id,
                      callerId: call.callerId,
                      callerName: call.callerName,
                      callerAvatar: call.callerAvatar,
                      channelId: call.channelId,
                      isVideoCall: call.isVideo,
                      isIncoming: true,
                    ),
                  ),
                )
                .then((_) {
                  _lastCallId = null;
                  _isShowingCall = false;
                  debugPrint('✅ CallListener: Call screen closed');
                });
          });
        }

        return const SizedBox.shrink();
      },
    );
  }
}
