import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/notification_repository.dart';

// User notifications provider
final userNotificationsProvider = StreamProvider.family<List<NotificationModel>, String>(
  (ref, userId) {
    return ref.watch(notificationRepositoryProvider).getUserNotifications(userId);
  },
);

// Unread count provider
final unreadCountProvider = StreamProvider.family<int, String>(
  (ref, userId) {
    return ref.watch(notificationRepositoryProvider).getUnreadCount(userId);
  },
);
