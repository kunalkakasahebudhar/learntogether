import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/notification_provider.dart';
import 'package:learntogether/models/notification_model.dart';
import 'package:learntogether/shared/widgets/animated_widgets.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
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
              child: _buildHeader(context),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F9FE),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Consumer<NotificationProvider>(
                  builder: (context, notificationProvider, child) {
                    return Column(
                      children: [
                        SizedBox(
                          height: ResponsiveHelper.getResponsivePadding(
                            context,
                            20,
                          ),
                        ),
                        SlideInAnimation(
                          delay: const Duration(milliseconds: 200),
                          child: _buildTabSelector(
                            context,
                            notificationProvider,
                          ),
                        ),
                        SizedBox(
                          height: ResponsiveHelper.getResponsivePadding(
                            context,
                            20,
                          ),
                        ),
                        Expanded(
                          child: _buildNotificationsList(
                            context,
                            notificationProvider,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
        child: Consumer<NotificationProvider>(
          builder: (context, notificationProvider, child) {
            return Column(
              children: [
                Row(
                  children: [
                    // Back button
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: EdgeInsets.all(
                          ResponsiveHelper.getResponsivePadding(context, 8),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: ResponsiveHelper.getIconSize(context, 24),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: ResponsiveHelper.getResponsivePadding(context, 16),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifications',
                            style: GoogleFonts.poppins(
                              fontSize: ResponsiveHelper.getResponsiveFontSize(
                                context,
                                28,
                              ),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${notificationProvider.unreadCount} unread notification${notificationProvider.unreadCount != 1 ? 's' : ''}',
                            style: GoogleFonts.poppins(
                              fontSize: ResponsiveHelper.getResponsiveFontSize(
                                context,
                                14,
                              ),
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (notificationProvider.unreadCount > 0)
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          notificationProvider.markAllAsRead();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'All notifications marked as read',
                                style: GoogleFonts.poppins(),
                              ),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveHelper.getResponsivePadding(
                              context,
                              12,
                            ),
                            vertical: ResponsiveHelper.getResponsivePadding(
                              context,
                              8,
                            ),
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.done_all,
                                color: Colors.white,
                                size: ResponsiveHelper.getIconSize(context, 16),
                              ),
                              SizedBox(
                                width: ResponsiveHelper.getResponsivePadding(
                                  context,
                                  6,
                                ),
                              ),
                              Text(
                                'Mark all',
                                style: GoogleFonts.poppins(
                                  fontSize:
                                      ResponsiveHelper.getResponsiveFontSize(
                                        context,
                                        12,
                                      ),
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabSelector(
    BuildContext context,
    NotificationProvider notificationProvider,
  ) {
    final padding = ResponsiveHelper.getScreenPadding(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding.left),
      child: Row(
        children: [
          Expanded(
            child: _buildTab(
              context,
              'All (${notificationProvider.totalCount})',
              !notificationProvider.showUnreadOnly,
              () {
                HapticFeedback.lightImpact();
                notificationProvider.setShowUnreadOnly(false);
              },
            ),
          ),
          SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 12)),
          Expanded(
            child: _buildTab(
              context,
              'Unread (${notificationProvider.unreadCount})',
              notificationProvider.showUnreadOnly,
              () {
                HapticFeedback.lightImpact();
                notificationProvider.setShowUnreadOnly(true);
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
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 13),
            fontWeight: FontWeight.w600,
            color: isSelected
                ? const Color(0xFF2D3748)
                : const Color(0xFF9CA3AF),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationsList(
    BuildContext context,
    NotificationProvider notificationProvider,
  ) {
    final notifications = notificationProvider.notifications;
    final padding = ResponsiveHelper.getScreenPadding(context);

    if (notifications.isEmpty) {
      return Center(
        child: FadeInAnimation(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.notifications_none,
                size: ResponsiveHelper.getIconSize(context, 80),
                color: Colors.grey.withValues(alpha: 0.3),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsivePadding(context, 16),
              ),
              Text(
                notificationProvider.showUnreadOnly
                    ? 'No unread notifications'
                    : 'No notifications yet',
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 16),
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        padding.left,
        0,
        padding.right,
        ResponsiveHelper.getResponsivePadding(context, 20),
      ),
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        return StaggeredListAnimation(
          index: index,
          child: _buildNotificationCard(
            context,
            notifications[index],
            notificationProvider,
          ),
        );
      },
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    NotificationModel notification,
    NotificationProvider provider,
  ) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) {
        HapticFeedback.mediumImpact();
        provider.deleteNotification(notification.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Notification deleted', style: GoogleFonts.poppins()),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                // In a real app, you'd restore the notification here
              },
            ),
          ),
        );
      },
      background: Container(
        margin: EdgeInsets.only(
          bottom: ResponsiveHelper.getResponsivePadding(context, 12),
        ),
        padding: EdgeInsets.only(
          right: ResponsiveHelper.getResponsivePadding(context, 20),
        ),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        child: Icon(
          Icons.delete,
          color: Colors.white,
          size: ResponsiveHelper.getIconSize(context, 24),
        ),
      ),
      child: AnimatedCard(
        onTap: () {
          HapticFeedback.lightImpact();
          if (!notification.isRead) {
            provider.markAsRead(notification.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Marked as read', style: GoogleFonts.poppins()),
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }
        },
        padding: EdgeInsets.all(
          ResponsiveHelper.getResponsivePadding(context, 16),
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: notification.isRead
                ? Colors.black.withValues(alpha: 0.05)
                : const Color(0xFF6B5FFF).withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: ResponsiveHelper.getIconSize(context, 48),
              height: ResponsiveHelper.getIconSize(context, 48),
              decoration: BoxDecoration(
                color: notification.iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                notification.icon,
                color: notification.iconColor,
                size: ResponsiveHelper.getIconSize(context, 24),
              ),
            ),
            SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: GoogleFonts.poppins(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(
                              context,
                              14,
                            ),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D3748),
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        PulseAnimation(
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF6B5FFF),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(
                    height: ResponsiveHelper.getResponsivePadding(context, 4),
                  ),
                  Text(
                    notification.message,
                    style: GoogleFonts.poppins(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(
                        context,
                        13,
                      ),
                      color: const Color(0xFF6B7280),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(
                    height: ResponsiveHelper.getResponsivePadding(context, 8),
                  ),
                  Text(
                    notification.timeAgo,
                    style: GoogleFonts.poppins(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(
                        context,
                        12,
                      ),
                      color: const Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 8)),
            GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                provider.deleteNotification(notification.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Notification deleted',
                      style: GoogleFonts.poppins(),
                    ),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              child: Padding(
                padding: EdgeInsets.all(
                  ResponsiveHelper.getResponsivePadding(context, 4),
                ),
                child: Icon(
                  Icons.delete_outline,
                  size: ResponsiveHelper.getIconSize(context, 20),
                  color: const Color(0xFF9CA3AF),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
