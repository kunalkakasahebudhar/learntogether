import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/message_provider.dart';
import 'package:learntogether/models/message_model.dart';
import 'package:learntogether/models/group_chat_model.dart';
import 'package:learntogether/shared/widgets/animated_widgets.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';
import 'package:learntogether/screens/messages/chat_detail_screen.dart';
import 'package:learntogether/screens/messages/select_contact_screen.dart';
import 'package:learntogether/screens/messages/create_group_screen.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MessageProvider>(
      builder: (context, messageProvider, child) {
        return Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6B5FFF), Color(0xFF4CAF50)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  FadeInAnimation(
                    duration: const Duration(milliseconds: 400),
                    child: _buildHeader(context, messageProvider),
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: ResponsiveHelper.getResponsivePadding(
                              context,
                              20,
                            ),
                          ),
                          SlideInAnimation(
                            delay: const Duration(milliseconds: 200),
                            child: _buildTabSelector(context, messageProvider),
                          ),
                          SizedBox(
                            height: ResponsiveHelper.getResponsivePadding(
                              context,
                              20,
                            ),
                          ),
                          Expanded(
                            child: _buildMessagesList(context, messageProvider),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: ResponsiveHelper.getResponsivePadding(context, 20),
              bottom: 100,
              child: ScaleInAnimation(
                delay: const Duration(milliseconds: 600),
                child: _buildFloatingActionButton(context),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, MessageProvider messageProvider) {
    final padding = ResponsiveHelper.getScreenPadding(context);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          padding.left,
          ResponsiveHelper.getResponsivePadding(context, 20),
          padding.right,
          ResponsiveHelper.getResponsivePadding(context, 30),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Messages',
              style: GoogleFonts.poppins(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, 28),
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(
              height: ResponsiveHelper.getResponsivePadding(context, 20),
            ),
            _buildSearchBar(context, messageProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(
    BuildContext context,
    MessageProvider messageProvider,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveHelper.getResponsivePadding(context, 20),
        vertical: ResponsiveHelper.getResponsivePadding(context, 14),
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            color: Colors.white.withValues(alpha: 0.8),
            size: ResponsiveHelper.getIconSize(context, 22),
          ),
          SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 12)),
          Expanded(
            child: TextField(
              onChanged: (value) => messageProvider.searchMessages(value),
              cursorColor: Colors.white,
              cursorWidth: 2.0,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, 15),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
              decoration: InputDecoration(
                hintText: 'Search messages...',
                hintStyle: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 15),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                fillColor: Colors.transparent,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSelector(
    BuildContext context,
    MessageProvider messageProvider,
  ) {
    final padding = ResponsiveHelper.getScreenPadding(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding.left),
      child: Row(
        children: [
          Expanded(
            child: _buildTab(
              context,
              'Direct Chats',
              Icons.chat_bubble_outline,
              messageProvider.isDirectChatsSelected,
              () {
                HapticFeedback.lightImpact();
                messageProvider.setDirectChatsSelected(true);
              },
            ),
          ),
          SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 12)),
          Expanded(
            child: _buildTab(
              context,
              'Groups',
              Icons.groups_outlined,
              !messageProvider.isDirectChatsSelected,
              () {
                HapticFeedback.lightImpact();
                messageProvider.setDirectChatsSelected(false);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(
    BuildContext context,
    String label,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          vertical: ResponsiveHelper.getResponsivePadding(context, 14),
        ),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF6B5FFF), Color(0xFF8B7FFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: const Color(0xFF6B5FFF).withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : const Color(0xFF6B5FFF),
              size: ResponsiveHelper.getIconSize(context, 20),
            ),
            SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 8)),
            Flexible(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF6B5FFF),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessagesList(
    BuildContext context,
    MessageProvider messageProvider,
  ) {
    if (messageProvider.isDirectChatsSelected) {
      return _buildDirectChatsList(context, messageProvider);
    } else {
      return _buildGroupChatsList(context, messageProvider);
    }
  }

  Widget _buildDirectChatsList(
    BuildContext context,
    MessageProvider messageProvider,
  ) {
    final messages = messageProvider.messages;
    final padding = ResponsiveHelper.getScreenPadding(context);

    if (messages.isEmpty) {
      return Center(
        child: FadeInAnimation(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.chat_bubble_outline,
                size: ResponsiveHelper.getIconSize(context, 80),
                color: Colors.grey.withValues(alpha: 0.3),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsivePadding(context, 16),
              ),
              Text(
                'No messages yet',
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 16),
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(padding.left, 0, padding.right, 120),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        return StaggeredListAnimation(
          index: index,
          child: _buildMessageCard(context, messages[index]),
        );
      },
    );
  }

  Widget _buildGroupChatsList(
    BuildContext context,
    MessageProvider messageProvider,
  ) {
    final groups = messageProvider.groupChats;
    final padding = ResponsiveHelper.getScreenPadding(context);

    if (groups.isEmpty) {
      return Center(
        child: FadeInAnimation(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.groups_outlined,
                size: ResponsiveHelper.getIconSize(context, 80),
                color: Colors.grey.withValues(alpha: 0.3),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsivePadding(context, 16),
              ),
              Text(
                'No groups yet',
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 16),
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(padding.left, 0, padding.right, 120),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        return StaggeredListAnimation(
          index: index,
          child: _buildGroupChatCard(context, groups[index]),
        );
      },
    );
  }

  Widget _buildMessageCard(BuildContext context, Message message) {
    final messageProvider = Provider.of<MessageProvider>(context, listen: false);

    return Dismissible(
      key: Key(message.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEF5350),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Delete Chat', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            content: Text(
              'Delete chat with ${message.senderName}?',
              style: GoogleFonts.poppins(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('Cancel', style: GoogleFonts.poppins(color: const Color(0xFF6B7280))),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF5350),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Delete', style: GoogleFonts.poppins(color: Colors.white)),
              ),
            ],
          ),
        ) ?? false;
      },
      onDismissed: (_) => messageProvider.deleteConversation(message.id),
      child: AnimatedCard(
        onTap: () {
          HapticFeedback.mediumImpact();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatDetailScreen(
                chatId: message.id,
                chatName: message.senderName,
                chatAvatar: message.senderAvatar,
                isOnline: message.isOnline,
                isGroup: false,
              ),
            ),
          );
        },
        padding: EdgeInsets.all(
          ResponsiveHelper.getResponsivePadding(context, 16),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: ResponsiveHelper.getIconSize(context, 56),
                  height: ResponsiveHelper.getIconSize(context, 56),
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      message.senderAvatar,
                      style: TextStyle(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(
                          context,
                          28,
                        ),
                      ),
                    ),
                  ),
                ),
                if (message.isOnline)
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).cardColor,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          message.senderName,
                          style: GoogleFonts.poppins(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(
                              context,
                              16,
                            ),
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).textTheme.titleMedium?.color,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        message.timeAgo,
                        style: GoogleFonts.poppins(
                          fontSize: ResponsiveHelper.getResponsiveFontSize(
                            context,
                            12,
                          ),
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: ResponsiveHelper.getResponsivePadding(context, 4),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          message.lastMessage,
                          style: GoogleFonts.poppins(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(
                              context,
                              14,
                            ),
                            color: const Color(0xFF6B7280),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (message.unreadCount > 0) ...[
                        SizedBox(
                          width: ResponsiveHelper.getResponsivePadding(
                            context,
                            8,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveHelper.getResponsivePadding(
                              context,
                              8,
                            ),
                            vertical: ResponsiveHelper.getResponsivePadding(
                              context,
                              4,
                            ),
                          ),
                          decoration: const BoxDecoration(
                            color: Color(0xFF6B5FFF),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${message.unreadCount}',
                            style: GoogleFonts.poppins(
                              fontSize: ResponsiveHelper.getResponsiveFontSize(
                                context,
                                11,
                              ),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupChatCard(BuildContext context, GroupChat group) {
    return AnimatedCard(
      onTap: () {
        HapticFeedback.mediumImpact();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailScreen(
              chatId: group.id,
              chatName: group.name,
              chatAvatar: '👥',
              isOnline: false,
              isGroup: true,
            ),
          ),
        );
      },
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, 16),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Row(
        children: [
          Container(
            width: ResponsiveHelper.getIconSize(context, 56),
            height: ResponsiveHelper.getIconSize(context, 56),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  group.iconColor,
                  group.iconColor.withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              group.icon,
              color: Colors.white,
              size: ResponsiveHelper.getIconSize(context, 28),
            ),
          ),
          SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        group.name,
                        style: GoogleFonts.poppins(
                          fontSize: ResponsiveHelper.getResponsiveFontSize(
                            context,
                            16,
                          ),
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).textTheme.titleMedium?.color,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(
                      width: ResponsiveHelper.getResponsivePadding(context, 8),
                    ),
                    Text(
                      group.timeAgo,
                      style: GoogleFonts.poppins(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(
                          context,
                          12,
                        ),
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: ResponsiveHelper.getResponsivePadding(context, 4),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${group.lastMessageSender}: ${group.lastMessage}',
                        style: GoogleFonts.poppins(
                          fontSize: ResponsiveHelper.getResponsiveFontSize(
                            context,
                            14,
                          ),
                          color: const Color(0xFF6B7280),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (group.unreadCount > 0) ...[
                      SizedBox(
                        width: ResponsiveHelper.getResponsivePadding(
                          context,
                          8,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveHelper.getResponsivePadding(
                            context,
                            8,
                          ),
                          vertical: ResponsiveHelper.getResponsivePadding(
                            context,
                            4,
                          ),
                        ),
                        decoration: const BoxDecoration(
                          color: Color(0xFF6B5FFF),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${group.unreadCount}',
                          style: GoogleFonts.poppins(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(
                              context,
                              11,
                            ),
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(
                  height: ResponsiveHelper.getResponsivePadding(context, 6),
                ),
                Text(
                  '${group.memberCount} members',
                  style: GoogleFonts.poppins(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      12,
                    ),
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton(BuildContext context) {
    return Consumer<MessageProvider>(
      builder: (context, messageProvider, child) {
        return GestureDetector(
          onTap: () async {
            HapticFeedback.mediumImpact();

            if (messageProvider.isDirectChatsSelected) {
              // Open contact selector for new chat
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const SelectContactScreen(isForGroup: false),
                ),
              );
            } else {
              // Open contact selector for new group
              final selectedIds = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const SelectContactScreen(isForGroup: true),
                ),
              );

              if (selectedIds != null &&
                  selectedIds is List<String> &&
                  selectedIds.isNotEmpty) {
                // Navigate to create group screen
                if (context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CreateGroupScreen(selectedContactIds: selectedIds),
                    ),
                  );
                }
              }
            }
          },
          child: Container(
            width: ResponsiveHelper.getIconSize(context, 60),
            height: ResponsiveHelper.getIconSize(context, 60),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6B5FFF), Color(0xFF8B7FFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6B5FFF).withValues(alpha: 0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              messageProvider.isDirectChatsSelected
                  ? Icons.chat
                  : Icons.group_add,
              color: Colors.white,
              size: ResponsiveHelper.getIconSize(context, 28),
            ),
          ),
        );
      },
    );
  }
}
