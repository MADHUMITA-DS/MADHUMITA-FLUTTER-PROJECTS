import 'user.dart';

class Comment {
  final String id;
  final String tweetId;
  final User author;
  final String content;
  final DateTime createdAt;
  final int likes;
  final bool isLiked;

  Comment({
    required this.id,
    required this.tweetId,
    required this.author,
    required this.content,
    DateTime? createdAt,
    this.likes = 0,
    this.isLiked = false,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tweetId': tweetId,
      'author': author.toJson(),
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'likes': likes,
      'isLiked': isLiked,
    };
  }

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      tweetId: json['tweetId'],
      author: User.fromJson(json['author']),
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      likes: json['likes'] ?? 0,
      isLiked: json['isLiked'] ?? false,
    );
  }

  Comment copyWith({
    String? id,
    String? tweetId,
    User? author,
    String? content,
    DateTime? createdAt,
    int? likes,
    bool? isLiked,
  }) {
    return Comment(
      id: id ?? this.id,
      tweetId: tweetId ?? this.tweetId,
      author: author ?? this.author,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}
