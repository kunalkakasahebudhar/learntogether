import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/chat_provider.dart';
import 'package:learntogether/providers/message_provider.dart';
import 'package:learntogether/models/chat_message.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';
import 'package:learntogether/shared/widgets/animated_widgets.dart';
import 'package:learntogether/screens/messages/user_profile_screen.dart';
import 'package:learntogether/screens/messages/call_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:learntogether/providers/call_provider.dart';
import 'package:learntogether/screens/messages/group_profile_screen.dart';
import 'package:audioplayers/audioplayers.dart';

class ChatDetailScreen extends StatefulWidget {
  final String chatId;
  final String chatName;
  final String chatAvatar;
  final bool isOnline;
  final bool isGroup;

  const ChatDetailScreen({
    super.key,
    required this.chatId,
    required this.chatName,
    required this.chatAvatar,
    this.isOnline = false,
    this.isGroup = false,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  String? _playingMessageId;

  @override
  void initState() {
    super.initState();
    // Load messages for this chat
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().loadMessages(
        widget.chatId,
        isGroup: widget.isGroup,
      );

      // Mark as read based on chat type (Placeholder for now)
      if (widget.isGroup) {
        context.read<MessageProvider>().markGroupAsRead(widget.chatId);
      } else {
        context.read<MessageProvider>().markChatAsRead(widget.chatId);
      }

      // Mark all messages as read
      _markAllMessagesAsRead();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isGroup) {
      return StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('groups')
            .doc(widget.chatId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            final List<dynamic> members = data['members'] ?? [];
            final String currentUid =
                FirebaseAuth.instance.currentUser?.uid ?? '';
            if (!members.contains(currentUid)) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) Navigator.pop(context);
              });
              return const Scaffold(
                body: Center(child: Text("No longer a member of this group")),
              );
            }
          }
          return _buildChatUI(context);
        },
      );
    }
    return _buildChatUI(context);
  }

  Widget _buildChatUI(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, chatProvider, child) {
                final messages = chatProvider.currentChatMessages;

                if (messages.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.all(
                    ResponsiveHelper.getResponsivePadding(context, 16),
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final reversedIndex = messages.length - 1 - index;
                    return StaggeredListAnimation(
                      index: index,
                      child: _buildMessageBubble(messages[reversedIndex]),
                    );
                  },
                );
              },
            ),
          ),
          _buildMessageInput(context),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          if (widget.isGroup) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GroupProfileScreen(
                  groupId: widget.chatId,
                  groupName: widget.chatName,
                  groupAvatar: widget.chatAvatar,
                ),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  final currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';
                  final peerUid = widget.chatId.contains('_')
                      ? widget.chatId.split('_').firstWhere((p) => p != currentUid, orElse: () => widget.chatId)
                      : widget.chatId;
                  return UserProfileScreen(
                    userId: peerUid,
                    userName: widget.chatName,
                    userAvatar: widget.chatAvatar,
                    isOnline: widget.isOnline,
                    chatId: widget.chatId,
                  );
                },
              ),
            );
          }
        },
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).dividerColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      widget.chatAvatar,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
                if (widget.isOnline && !widget.isGroup)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.chatName,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!widget.isGroup)
                    Text(
                      widget.isOnline ? 'Online' : 'Offline',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: widget.isOnline
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFF9CA3AF),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        // Voice and Video Call - only for personal chats
        if (!widget.isGroup) ...[
          IconButton(
            icon: const Icon(Icons.call, color: Color(0xFF6B5FFF)),
            onPressed: () {
              HapticFeedback.mediumImpact();
              _showCallDialog(context, isVideo: false);
            },
          ),
          IconButton(
            icon: const Icon(Icons.videocam, color: Color(0xFF6B5FFF)),
            onPressed: () {
              HapticFeedback.mediumImpact();
              _showCallDialog(context, isVideo: true);
            },
          ),
        ],
        // More Options
        PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
          onSelected: (value) {
            HapticFeedback.lightImpact();
            _handleMenuAction(value);
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'clear',
              child: Row(
                children: [
                  const Icon(Icons.delete_outline, size: 20),
                  const SizedBox(width: 12),
                  Text('Clear Chat', style: GoogleFonts.poppins()),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'remove',
              child: Row(
                children: [
                  const Icon(Icons.person_remove_outlined, size: 20, color: Colors.red),
                  const SizedBox(width: 12),
                  Text('Remove Friend', style: GoogleFonts.poppins(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: FadeInAnimation(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF6B5FFF).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                size: 50,
                color: Color(0xFF6B5FFF),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No messages yet',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.titleLarge?.color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start the conversation!',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isSentByMe = message.isSentByMe;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isSentByMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isSentByMe && !widget.isGroup) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  message.senderAvatar,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isSentByMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (!isSentByMe && widget.isGroup)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 4),
                    child: Text(
                      message.senderName,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B5FFF),
                      ),
                    ),
                  ),
                _buildMessageContent(message, isSentByMe),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        message.timeString,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                      if (isSentByMe) ...[
                        const SizedBox(width: 4),
                        _buildMessageStatusIcon(message),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isSentByMe) const SizedBox(width: 40),
          if (!isSentByMe && !widget.isGroup) const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildMessageContent(ChatMessage message, bool isSentByMe) {
    switch (message.type) {
      case MessageType.text:
        return _buildTextMessage(message, isSentByMe);
      case MessageType.image:
        return _buildImageMessage(message, isSentByMe);
      case MessageType.voice:
        return _buildVoiceMessage(message, isSentByMe);
      case MessageType.file:
        return _buildFileMessage(message, isSentByMe);
    }
  }

  Widget _buildTextMessage(ChatMessage message, bool isSentByMe) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: isSentByMe
            ? const LinearGradient(
                colors: [Color(0xFF6B5FFF), Color(0xFF8B7FFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isSentByMe ? null : Theme.of(context).cardColor,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isSentByMe ? 16 : 4),
          bottomRight: Radius.circular(isSentByMe ? 4 : 16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.3
                  : 0.05,
            ),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        message.content,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: isSentByMe
              ? Colors.white
              : Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
    );
  }

  Widget _buildImageMessage(ChatMessage message, bool isSentByMe) {
    return GestureDetector(
      onTap: () {
        if (message.mediaUrl != null && message.mediaUrl!.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Scaffold(
                backgroundColor: Colors.black,
                appBar: AppBar(
                  backgroundColor: Colors.black,
                  iconTheme: const IconThemeData(color: Colors.white),
                ),
                body: Center(
                  child: InteractiveViewer(
                    child: Image.network(message.mediaUrl!),
                  ),
                ),
              ),
            ),
          );
        }
      },
      child: Container(
        constraints: const BoxConstraints(maxWidth: 250),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 200,
                width: double.infinity,
                color: Colors.grey[300],
                child: message.mediaUrl != null && message.mediaUrl!.isNotEmpty
                    ? Image.network(
                        message.mediaUrl!,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          debugPrint('❌ Image error: $error');
                          debugPrint('URL: ${message.mediaUrl}');
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.broken_image,
                                  size: 50,
                                  color: Colors.grey,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Failed to load',
                                  style: GoogleFonts.poppins(fontSize: 10),
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    : const Center(
                        child: Icon(Icons.image, size: 50, color: Colors.grey),
                      ),
            ),
            if (message.content.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                color: isSentByMe ? const Color(0xFF6B5FFF) : Colors.white,
                child: Text(
                  message.content,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: isSentByMe
                        ? Colors.white
                        : Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildVoiceMessage(ChatMessage message, bool isSentByMe) {
    final isPlaying = _playingMessageId == message.id;
    return GestureDetector(
      onTap: () async {
        if (isPlaying) {
          await _audioPlayer.stop();
          setState(() => _playingMessageId = null);
        } else {
          try {
            setState(() => _playingMessageId = message.id);
            await _audioPlayer.play(UrlSource(message.mediaUrl!));
            _audioPlayer.onPlayerComplete.listen((_) {
              if (mounted) setState(() => _playingMessageId = null);
            });
          } catch (e) {
            debugPrint('❌ Play error: $e');
            setState(() => _playingMessageId = null);
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isSentByMe
              ? const LinearGradient(
                  colors: [Color(0xFF6B5FFF), Color(0xFF8B7FFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSentByMe ? null : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: Theme.of(context).brightness == Brightness.dark
                    ? 0.3
                    : 0.05,
              ),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPlaying ? Icons.pause : Icons.play_arrow,
              color: isSentByMe ? Colors.white : const Color(0xFF6B5FFF),
            ),
            const SizedBox(width: 8),
            Container(
              width: 100,
              height: 2,
              decoration: BoxDecoration(
                color: (isSentByMe ? Colors.white : const Color(0xFF6B5FFF))
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${message.voiceDuration ?? 0}s',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: isSentByMe
                    ? Colors.white
                    : Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileMessage(ChatMessage message, bool isSentByMe) {
    return GestureDetector(
      onTap: () async {
        if (message.mediaUrl != null && message.mediaUrl!.isNotEmpty) {
          try {
            final uri = Uri.parse(message.mediaUrl!);
            await launchUrl(uri, mode: LaunchMode.externalApplication);
            debugPrint('✅ Opening document: ${message.mediaUrl}');
          } catch (e) {
            debugPrint('❌ Error opening document: $e');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Could not open document', style: GoogleFonts.poppins()),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
        gradient: isSentByMe
            ? const LinearGradient(
                colors: [Color(0xFF6B5FFF), Color(0xFF8B7FFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isSentByMe ? null : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.3
                  : 0.05,
            ),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (isSentByMe ? Colors.white : const Color(0xFF6B5FFF))
                  .withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.insert_drive_file,
              color: isSentByMe ? Colors.white : const Color(0xFF6B5FFF),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.content,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSentByMe
                      ? Colors.white
                      : Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              Text(
                'Document',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color:
                      (isSentByMe
                              ? Colors.white
                              : Theme.of(context).textTheme.bodyLarge?.color)
                          ?.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildMessageStatusIcon(ChatMessage message) {
    switch (message.status) {
      case MessageStatus.sending:
        return SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).dividerColor,
            ),
          ),
        );
      case MessageStatus.sent:
        return Icon(
          Icons.check,
          size: 16,
          color: Theme.of(context).textTheme.bodySmall?.color,
        );
      case MessageStatus.delivered:
        return Icon(
          Icons.done_all,
          size: 16,
          color: Theme.of(context).textTheme.bodySmall?.color,
        );
      case MessageStatus.read:
        return const Icon(
          Icons.done_all,
          size: 16,
          color: Color(0xFF4CAF50), // Green for read
        );
    }
  }

  Widget _buildMessageInput(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, 16),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.3
                  : 0.05,
            ),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Attachment Button
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                _showAttachmentOptions(context);
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.add,
                  color: Color(0xFF6B5FFF),
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Message Input Field
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _messageController,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    hintStyle: GoogleFonts.poppins(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  maxLines: null,
                  textInputAction: TextInputAction.newline,
                  onChanged: (value) {
                    setState(() {}); // Rebuild to update send button state
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Send Button
            GestureDetector(
              onTap: _messageController.text.trim().isNotEmpty
                  ? () {
                      HapticFeedback.lightImpact();
                      _sendMessage();
                    }
                  : null,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: _messageController.text.trim().isNotEmpty
                      ? const LinearGradient(
                          colors: [Color(0xFF6B5FFF), Color(0xFF8B7FFF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: _messageController.text.trim().isEmpty
                      ? Theme.of(context).dividerColor.withValues(alpha: 0.1)
                      : null,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: _messageController.text.trim().isNotEmpty
                      ? [
                          BoxShadow(
                            color: const Color(
                              0xFF6B5FFF,
                            ).withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  Icons.send,
                  color: _messageController.text.trim().isNotEmpty
                      ? Colors.white
                      : Theme.of(context).textTheme.bodySmall?.color,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Microphone Button
            GestureDetector(
              onLongPress: () {
                HapticFeedback.mediumImpact();
                setState(() => _isRecording = true);
                _startVoiceRecording();
              },
              onLongPressEnd: (_) {
                setState(() => _isRecording = false);
                _stopVoiceRecording();
              },
              onTap: () {
                HapticFeedback.lightImpact();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Hold to record voice message',
                      style: GoogleFonts.poppins(),
                    ),
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: _isRecording
                      ? const LinearGradient(
                          colors: [Color(0xFFFF5722), Color(0xFFFF7043)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : const LinearGradient(
                          colors: [Color(0xFF2196F3), Color(0xFF42A5F5)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color:
                          (_isRecording
                                  ? const Color(0xFFFF5722)
                                  : const Color(0xFF2196F3))
                              .withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  _isRecording ? Icons.mic : Icons.mic_none,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    HapticFeedback.lightImpact();

    context.read<ChatProvider>().sendMessage(
      chatId: widget.chatId,
      content: text,
      type: MessageType.text,
      isGroup: widget.isGroup,
    );

    // Update the chat in messages list based on chat type
    if (widget.isGroup) {
      // Update group chat
      context.read<MessageProvider>().updateGroupLastMessage(
        widget.chatId,
        text,
        'You',
      );
    } else {
      // Create or update direct chat
      context.read<MessageProvider>().createOrUpdateDirectChat(
        chatId: widget.chatId,
        senderName: widget.chatName,
        senderAvatar: widget.chatAvatar,
        lastMessage: text,
        isOnline: widget.isOnline,
        unreadCount: 0, // No unread since we're in the chat
      );
    }

    _messageController.clear();

    // Scroll to bottom after sending
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  void _markAllMessagesAsRead() {
    // Mark all messages in this chat as read
    final chatProvider = context.read<ChatProvider>();

    // This will trigger the ChatProvider to mark messages as read
    // The actual implementation would update message status to read
    Future.delayed(const Duration(milliseconds: 500), () {
      // Simulate marking messages as read
      if (mounted) {
        chatProvider.markAsRead(widget.chatId);
      }
    });
  }

  void _showAttachmentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildAttachmentOption(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  color: const Color(0xFF6B5FFF),
                  onTap: () async {
                    Navigator.pop(context);
                    await context.read<ChatProvider>().sendImageFromGallery(
                      widget.chatId,
                      widget.isGroup,
                    );
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  color: const Color(0xFF4CAF50),
                  onTap: () async {
                    Navigator.pop(context);
                    await context.read<ChatProvider>().sendImageFromCamera(
                      widget.chatId,
                      widget.isGroup,
                    );
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.insert_drive_file,
                  label: 'Document',
                  color: const Color(0xFFFF9800),
                  onTap: () async {
                    Navigator.pop(context);
                    await context.read<ChatProvider>().sendFile(
                      widget.chatId,
                      widget.isGroup,
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }

void _startVoiceRecording() {
    context.read<ChatProvider>().startRecording();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.mic, color: Colors.white),
            const SizedBox(width: 12),
            Text('Recording...', style: GoogleFonts.poppins()),
          ],
        ),
        backgroundColor: const Color(0xFF6B5FFF),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 60),
      ),
    );
  }

  void _stopVoiceRecording() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    context.read<ChatProvider>().stopRecording(widget.chatId, widget.isGroup);
  }

  void _showCallDialog(BuildContext context, {required bool isVideo}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              isVideo ? Icons.videocam : Icons.call,
              color: const Color(0xFF6B5FFF),
            ),
            const SizedBox(width: 12),
            Text(
              isVideo ? 'Video Call' : 'Voice Call',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        content: Text(
          'Start a ${isVideo ? 'video' : 'voice'} call with ${widget.chatName}?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _initiateCall(isVideo: isVideo);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6B5FFF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Call',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _initiateCall({required bool isVideo}) async {
    HapticFeedback.mediumImpact();
    final callProvider = context.read<CallProvider>();
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    List<String> participants = [];
    String receiverUid = widget.chatId;

    if (widget.isGroup) {
      // Fetch group members for group call
      final groupDoc = await FirebaseFirestore.instance
          .collection('groups')
          .doc(widget.chatId)
          .get();
      if (groupDoc.exists) {
        participants = List<String>.from(groupDoc.data()?['members'] ?? []);
      }
    } else {
      // For 1-to-1: Extract receiver UID from chatId if it's concatenated
      // chatId format could be: "userId" or "userId1_userId2"
      if (widget.chatId.contains('_')) {
        // It's a concatenated chatId, extract the other user's ID
        final parts = widget.chatId.split('_');
        receiverUid = parts.firstWhere((id) => id != currentUid, orElse: () => parts.last);
      }
      participants = [receiverUid];
    }

    // Create the call in Firestore
    await callProvider.makeCall(
      receiverId: receiverUid,
      receiverName: widget.chatName,
      receiverAvatar: widget.chatAvatar,
      isVideo: isVideo,
      isGroup: widget.isGroup,
      participants: participants,
    );

    if (!mounted) return;

    final call = callProvider.currentCall;
    if (call == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CallScreen(
          callId: call.id,
          callerId: call.callerId,
          callerName: call.receiverName,
          callerAvatar: call.receiverAvatar,
          channelId: call.channelId,
          isVideoCall: isVideo,
          isIncoming: false,
        ),
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'view_profile':
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => UserProfileScreen(
              userId: widget.chatId,
              userName: widget.chatName,
              userAvatar: widget.chatAvatar,
              isOnline: widget.isOnline,
            ),
          ),
        );
        break;
      case 'mute':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Chat muted', style: GoogleFonts.poppins()),
            behavior: SnackBarBehavior.floating,
          ),
        );
        break;
      case 'clear':
        _showClearChatDialog();
        break;
      case 'remove':
        _showRemoveFriendDialog();
        break;
    }
  }

  void _showRemoveFriendDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Remove Friend?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to remove ${widget.chatName} from your chats?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<ChatProvider>().removeFriend(widget.chatId);
              if (mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Remove', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showClearChatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Clear Chat?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'This will clear the chat for you only. Other participants will still see the messages.',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ChatProvider>().clearChat(widget.chatId);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Chat cleared', style: GoogleFonts.poppins()),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Clear',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
