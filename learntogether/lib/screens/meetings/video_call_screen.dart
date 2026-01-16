import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learntogether/services/agora_service/agora_service.dart';
import 'package:flutter/services.dart';

class VideoCallScreen extends StatefulWidget {
  final String channelName;

  const VideoCallScreen({super.key, required this.channelName});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  final AgoraService _agoraService = AgoraService();
  bool _localUserJoined = false;
  final List<int> _remoteUids = [];
  bool _muted = false;
  bool _videoDisabled = false;
  bool _isFrontCamera = true;

  @override
  void initState() {
    super.initState();
    _initAgora();
    // Force portrait mode for the call or allow rotation?
    // Usually, video calls handle both, but let's keep it flexible.
  }

  Future<void> _initAgora() async {
    try {
      await _agoraService.initAgora();

      _agoraService.engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            debugPrint("Local user ${connection.localUid} joined");
            setState(() {
              _localUserJoined = true;
            });
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            debugPrint("Remote user $remoteUid joined");
            setState(() {
              _remoteUids.add(remoteUid);
            });
          },
          onUserOffline:
              (
                RtcConnection connection,
                int remoteUid,
                UserOfflineReasonType reason,
              ) {
                debugPrint("Remote user $remoteUid left channel");
                setState(() {
                  _remoteUids.remove(remoteUid);
                });
              },
          onError: (ErrorCodeType err, String msg) {
            debugPrint("Agora Error: $err, $msg");
          },
        ),
      );

      await _agoraService.joinChannel(widget.channelName, 0);
    } catch (e) {
      debugPrint("Failed to join call: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: Could not join the video call")),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  void dispose() {
    _agoraService.leaveChannel();
    _agoraService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: Stack(children: [_viewRows(), _buildTopBar(), _buildToolbar()]),
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 40,
      left: 20,
      right: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock, color: Colors.green, size: 14),
                const SizedBox(width: 6),
                Text(
                  widget.channelName.toUpperCase(),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.switch_camera, color: Colors.white),
            onPressed: () {
              _agoraService.switchCamera();
              setState(() {
                _isFrontCamera = !_isFrontCamera;
              });
            },
          ),
        ],
      ),
    );
  }

  /// Helper function to get list of views
  List<Widget> _getRenderViews() {
    final List<Widget> list = [];
    if (_localUserJoined) {
      list.add(
        AgoraVideoView(
          controller: VideoViewController(
            rtcEngine: _agoraService.engine,
            canvas: const VideoCanvas(uid: 0),
          ),
        ),
      );
    }
    for (var uid in _remoteUids) {
      list.add(
        AgoraVideoView(
          controller: VideoViewController.remote(
            rtcEngine: _agoraService.engine,
            canvas: VideoCanvas(uid: uid),
            connection: RtcConnection(channelId: widget.channelName),
          ),
        ),
      );
    }
    return list;
  }

  /// Video view wrapper
  Widget _videoView(view) {
    return Expanded(child: Container(child: view));
  }

  /// Video view row wrapper
  Widget _expandedVideoRow(List<Widget> views) {
    final wrappedViews = views.map<Widget>(_videoView).toList();
    return Expanded(child: Row(children: wrappedViews));
  }

  /// Video layout wrapper
  Widget _viewRows() {
    final views = _getRenderViews();
    switch (views.length) {
      case 1:
        return Column(children: <Widget>[_videoView(views[0])]);
      case 2:
        return Column(
          children: <Widget>[
            _expandedVideoRow([views[0]]),
            _expandedVideoRow([views[1]]),
          ],
        );
      case 3:
        return Column(
          children: <Widget>[
            _expandedVideoRow(views.sublist(0, 2)),
            _expandedVideoRow(views.sublist(2, 3)),
          ],
        );
      case 4:
        return Column(
          children: <Widget>[
            _expandedVideoRow(views.sublist(0, 2)),
            _expandedVideoRow(views.sublist(2, 4)),
          ],
        );
      default:
        return views.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: Color(0xFF6B5FFF)),
                    const SizedBox(height: 20),
                    Text(
                      "Setting up your study session...",
                      style: GoogleFonts.poppins(color: Colors.white70),
                    ),
                  ],
                ),
              )
            : GridView.builder(
                itemCount: views.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                ),
                itemBuilder: (context, index) => views[index],
              );
    }
  }

  Widget _buildToolbar() {
    return Container(
      alignment: Alignment.bottomCenter,
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildActionButton(
            onPressed: () {
              setState(() => _muted = !_muted);
              _agoraService.toggleLocalAudio(!_muted);
            },
            icon: _muted ? Icons.mic_off : Icons.mic,
            color: _muted ? Colors.redAccent : Colors.white24,
          ),
          const SizedBox(width: 20),
          _buildActionButton(
            onPressed: () {
              HapticFeedback.heavyImpact();
              Navigator.pop(context);
            },
            icon: Icons.call_end,
            color: Colors.red,
            isEndCall: true,
          ),
          const SizedBox(width: 20),
          _buildActionButton(
            onPressed: () {
              setState(() => _videoDisabled = !_videoDisabled);
              _agoraService.toggleLocalVideo(!_videoDisabled);
            },
            icon: _videoDisabled ? Icons.videocam_off : Icons.videocam,
            color: _videoDisabled ? Colors.redAccent : Colors.white24,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required IconData icon,
    required Color color,
    bool isEndCall = false,
  }) {
    return RawMaterialButton(
      onPressed: onPressed,
      shape: const CircleBorder(),
      elevation: 2.0,
      fillColor: color,
      padding: EdgeInsets.all(isEndCall ? 15.0 : 12.0),
      child: Icon(icon, color: Colors.white, size: isEndCall ? 32.0 : 24.0),
    );
  }
}
