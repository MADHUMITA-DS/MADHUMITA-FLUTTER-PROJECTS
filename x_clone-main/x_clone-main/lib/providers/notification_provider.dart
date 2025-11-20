import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/notification.dart';
import '../models/user.dart';

class NotificationProvider extends ChangeNotifier {
  List<AppNotification> _notifications = [];
  bool _isLoading = false;

  List<AppNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  final _uuid = Uuid();

  NotificationProvider() {
    _loadInitialNotifications();
  }

  void _loadInitialNotifications() {
    final sampleUser = User(
      id: '1',
      username: 'elonmusk',
      displayName: 'Elon Musk',
      email: 'elon@x.com',
      isVerified: true,
    );

    final sampleUser2 = User(
      id: '2',
      username: 'BillGates',
      displayName: 'Bill Gates',
      email: 'bill@microsoft.com',
      isVerified: true,
    );

    _notifications = [
      AppNotification(
        id: _uuid.v4(),
        type: NotificationType.like,
        fromUser: sampleUser,
        createdAt: DateTime.now().subtract(Duration(minutes: 30)),
        isRead: false,
      ),
      AppNotification(
        id: _uuid.v4(),
        type: NotificationType.follow,
        fromUser: sampleUser2,
        createdAt: DateTime.now().subtract(Duration(hours: 2)),
        isRead: false,
      ),
      AppNotification(
        id: _uuid.v4(),
        type: NotificationType.retweet,
        fromUser: sampleUser,
        createdAt: DateTime.now().subtract(Duration(hours: 5)),
        isRead: true,
      ),
    ];

    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = AppNotification(
        id: _notifications[index].id,
        type: _notifications[index].type,
        fromUser: _notifications[index].fromUser,
        tweet: _notifications[index].tweet,
        text: _notifications[index].text,
        createdAt: _notifications[index].createdAt,
        isRead: true,
      );
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    _notifications = _notifications.map((notification) {
      return AppNotification(
        id: notification.id,
        type: notification.type,
        fromUser: notification.fromUser,
        tweet: notification.tweet,
        text: notification.text,
        createdAt: notification.createdAt,
        isRead: true,
      );
    }).toList();
    notifyListeners();
  }

  Future<void> refreshNotifications() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(Duration(seconds: 1));
    _loadInitialNotifications();

    _isLoading = false;
    notifyListeners();
  }
}
