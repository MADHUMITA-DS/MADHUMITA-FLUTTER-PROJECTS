import 'package:flutter/material.dart';
import '../models/notification.dart';
import '../utils/helpers.dart';

class NotificationItem extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const NotificationItem({
    super.key,
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: notification.isRead ? Colors.white : Colors.blue.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIcon(),
          SizedBox(width: 12),
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.grey.shade300,
            child: Text(
              notification.fromUser.displayName[0].toUpperCase(),
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: TextStyle(
                    fontWeight:
                        notification.isRead ? FontWeight.normal : FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  Helpers.formatTimestamp(notification.createdAt),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIcon() {
    Color iconColor;
    switch (notification.type) {
      case NotificationType.like:
        iconColor = Colors.pink;
        break;
      case NotificationType.retweet:
        iconColor = Colors.green;
        break;
      case NotificationType.follow:
        iconColor = Colors.blue;
        break;
      default:
        iconColor = Colors.grey;
    }

    return Icon(
      _getIconData(),
      color: iconColor,
      size: 24,
    );
  }

  IconData _getIconData() {
    switch (notification.type) {
      case NotificationType.like:
        return Icons.favorite;
      case NotificationType.retweet:
        return Icons.repeat;
      case NotificationType.reply:
        return Icons.chat_bubble_outline;
      case NotificationType.mention:
        return Icons.alternate_email;
      case NotificationType.follow:
        return Icons.person_add;
    }
  }
}
