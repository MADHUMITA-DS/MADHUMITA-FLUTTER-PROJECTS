import 'user.dart';
import 'tweet.dart';

enum NotificationType {
  like,
  retweet,
  reply,
  mention,
  follow,
}

class AppNotification {
  final String id;
  final NotificationType type;
  final User fromUser;
  final Tweet? tweet;
  final String? text;
  final DateTime createdAt;
  final bool isRead;

  AppNotification({
    required this.id,
    required this.type,
    required this.fromUser,
    this.tweet,
    this.text,
    DateTime? createdAt,
    this.isRead = false,
  }) : createdAt = createdAt ?? DateTime.now();

  String get title {
    switch (type) {
      case NotificationType.like:
        return '${fromUser.displayName} liked your post';
      case NotificationType.retweet:
        return '${fromUser.displayName} reposted your post';
      case NotificationType.reply:
        return '${fromUser.displayName} replied to your post';
      case NotificationType.mention:
        return '${fromUser.displayName} mentioned you';
      case NotificationType.follow:
        return '${fromUser.displayName} followed you';
    }
  }

  // Remove the icon getter - we'll handle it in the widget
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString(),
      'fromUser': fromUser.toJson(),
      'tweet': tweet?.toJson(),
      'text': text,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
    };
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      type: NotificationType.values.firstWhere(
        (e) => e.toString() == json['type'],
      ),
      fromUser: User.fromJson(json['fromUser']),
      tweet: json['tweet'] != null ? Tweet.fromJson(json['tweet']) : null,
      text: json['text'],
      createdAt: DateTime.parse(json['createdAt']),
      isRead: json['isRead'] ?? false,
    );
  }
}
