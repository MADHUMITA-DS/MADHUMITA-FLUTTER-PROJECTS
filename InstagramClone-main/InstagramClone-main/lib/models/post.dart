class Post {
  final String id;
  final String userId;
  final String username;
  final String profileImageUrl;
  final String imageUrl;
  final String caption;
  final DateTime timestamp;
  final int likes;
  final int comments;
  final bool isLiked;

  Post({
    required this.id,
    required this.userId,
    required this.username,
    required this.profileImageUrl,
    required this.imageUrl,
    required this.caption,
    required this.timestamp,
    required this.likes,
    required this.comments,
    required this.isLiked,
  });
}
