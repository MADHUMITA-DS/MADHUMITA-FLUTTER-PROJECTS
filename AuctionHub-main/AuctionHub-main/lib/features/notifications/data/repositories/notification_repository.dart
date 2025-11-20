import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notification_model.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository();
});

class NotificationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ✅ Get user notifications stream (NO INDEX NEEDED)
  Stream<List<NotificationModel>> getUserNotifications(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp',
            descending: true) // Using 'timestamp' not 'createdAt'
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NotificationModel.fromFirestore(doc))
            .toList());
  }

  // ✅ Create notification
  Future<void> createNotification({
    required String userId,
    required String title,
    required String body,
    required String type,
    String? auctionId,
    Map<String, dynamic>? data,
  }) async {
    await _firestore.collection('notifications').add({
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'auctionId': auctionId,
      'data': data,
      'read': false, // Using 'read' not 'isRead'
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // ✅ Mark as read
  Future<void> markAsRead(String notificationId) async {
    await _firestore
        .collection('notifications')
        .doc(notificationId)
        .update({'read': true}); // Using 'read' not 'isRead'
  }

  // ✅ Mark all as read (NO INDEX NEEDED - Filter in Dart)
  Future<void> markAllAsRead(String userId) async {
    final batch = _firestore.batch();

    // Get all notifications for user (no 'read' filter)
    final snapshot = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .get();

    // Filter and update unread ones in Dart
    for (var doc in snapshot.docs) {
      final data = doc.data();
      if (data['read'] == false) {
        // Filter here instead
        batch.update(doc.reference, {'read': true});
      }
    }

    await batch.commit();
  }

  // ✅ Delete notification
  Future<void> deleteNotification(String notificationId) async {
    await _firestore.collection('notifications').doc(notificationId).delete();
  }

  // ✅ Delete all notifications
  Future<void> deleteAllNotifications(String userId) async {
    final batch = _firestore.batch();

    final snapshot = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .get();

    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  // ✅ Get unread count (NO INDEX NEEDED - Filter in Dart)
  Stream<int> getUnreadCount(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      // Count unread in Dart instead of Firestore
      return snapshot.docs.where((doc) => doc.data()['read'] == false).length;
    });
  }

  // ✅ Get unread notifications (NO INDEX NEEDED - Filter in Dart)
  Stream<List<NotificationModel>> getUnreadNotifications(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      // Filter unread in Dart
      return snapshot.docs
          .map((doc) => NotificationModel.fromFirestore(doc))
          .where((notif) => !notif.read)
          .toList();
    });
  }
}
