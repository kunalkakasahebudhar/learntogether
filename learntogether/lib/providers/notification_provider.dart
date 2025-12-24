import 'package:flutter/material.dart';
import 'package:learntogether/models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  bool _showUnreadOnly = false;

  List<NotificationModel> get notifications => _showUnreadOnly
      ? _notifications.where((n) => !n.isRead).toList()
      : _notifications;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  int get totalCount => _notifications.length;

  bool get showUnreadOnly => _showUnreadOnly;

  NotificationProvider() {
    _loadMockNotifications();
  }

  void _loadMockNotifications() {
    final now = DateTime.now();

    _notifications = [
      NotificationModel(
        id: 'n1',
        title: 'New message from Sarah Lee',
        message: 'Thanks for the help with calculus!',
        timestamp: now.subtract(const Duration(minutes: 2)),
        type: NotificationType.message,
        isRead: false,
        icon: Icons.chat_bubble,
        iconColor: const Color(0xFF2196F3),
      ),
      NotificationModel(
        id: 'n2',
        title: 'Physics Study Group starting soon',
        message: 'Meeting starts in 30 minutes',
        timestamp: now.subtract(const Duration(minutes: 28)),
        type: NotificationType.meeting,
        isRead: false,
        icon: Icons.video_call,
        iconColor: const Color(0xFF9C27B0),
      ),
      NotificationModel(
        id: 'n3',
        title: 'Added to Chemistry Lab Partners',
        message: 'Emma Wilson added you to the group',
        timestamp: now.subtract(const Duration(hours: 1)),
        type: NotificationType.groupInvite,
        isRead: false,
        icon: Icons.group_add,
        iconColor: const Color(0xFF4CAF50),
      ),
      NotificationModel(
        id: 'n4',
        title: 'Study Reminder',
        message: "It's time for your daily study session",
        timestamp: now.subtract(const Duration(hours: 3)),
        type: NotificationType.reminder,
        isRead: true,
        icon: Icons.alarm,
        iconColor: const Color(0xFFFF9800),
      ),
      NotificationModel(
        id: 'n5',
        title: 'New study material uploaded',
        message: 'Mike Chen shared notes for Math 101',
        timestamp: now.subtract(const Duration(hours: 5)),
        type: NotificationType.system,
        isRead: true,
        icon: Icons.upload_file,
        iconColor: const Color(0xFF2196F3),
      ),
      NotificationModel(
        id: 'n6',
        title: 'Meeting reminder',
        message: 'Computer Science study group in 1 hour',
        timestamp: now.subtract(const Duration(hours: 8)),
        type: NotificationType.meeting,
        isRead: true,
        icon: Icons.video_call,
        iconColor: const Color(0xFF9C27B0),
      ),
    ];
    notifyListeners();
  }

  void setShowUnreadOnly(bool value) {
    _showUnreadOnly = value;
    notifyListeners();
  }

  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllAsRead() {
    _notifications = _notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();
    notifyListeners();
  }

  void deleteNotification(String notificationId) {
    _notifications.removeWhere((n) => n.id == notificationId);
    notifyListeners();
  }

  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }

  // Add notification for new message
  void addMessageNotification({
    required String senderName,
    required String message,
    required bool isGroup,
    String? groupName,
  }) {
    final notification = NotificationModel(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      title: isGroup
          ? 'New message in $groupName'
          : 'New message from $senderName',
      message: isGroup ? '$senderName: $message' : message,
      timestamp: DateTime.now(),
      type: NotificationType.message,
      isRead: false,
      icon: isGroup ? Icons.group : Icons.chat_bubble,
      iconColor: isGroup ? const Color(0xFF9C27B0) : const Color(0xFF2196F3),
    );

    _notifications.insert(0, notification);
    notifyListeners();
  }

  // Add notification for group invite
  void addGroupInviteNotification({
    required String groupName,
    required String inviterName,
  }) {
    final notification = NotificationModel(
      id: 'invite_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Added to $groupName',
      message: '$inviterName added you to the group',
      timestamp: DateTime.now(),
      type: NotificationType.groupInvite,
      isRead: false,
      icon: Icons.group_add,
      iconColor: const Color(0xFF4CAF50),
    );

    _notifications.insert(0, notification);
    notifyListeners();
  }
}
