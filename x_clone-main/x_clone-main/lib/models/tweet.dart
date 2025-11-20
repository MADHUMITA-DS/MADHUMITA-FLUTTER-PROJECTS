import 'user.dart';

class Tweet {
  final String id;
  final User author;
  final String content;
  final List<String> mediaUrls;
  final DateTime createdAt;
  final int likes;
  final int retweets;
  final int replies;
  final int views;
  final bool isLiked;
  final bool isRetweeted;
  final bool isBookmarked;
  final Tweet? replyTo;
  final Tweet? quotedTweet;

  Tweet({
    required this.id,
    required this.author,
    required this.content,
    this.mediaUrls = const [],
    DateTime? createdAt,
    this.likes = 0,
    this.retweets = 0,
    this.replies = 0,
    this.views = 0,
    this.isLiked = false,
    this.isRetweeted = false,
    this.isBookmarked = false,
    this.replyTo,
    this.quotedTweet,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author': author.toJson(),
      'content': content,
      'mediaUrls': mediaUrls,
      'createdAt': createdAt.toIso8601String(),
      'likes': likes,
      'retweets': retweets,
      'replies': replies,
      'views': views,
      'isLiked': isLiked,
      'isRetweeted': isRetweeted,
      'isBookmarked': isBookmarked,
      'replyTo': replyTo?.toJson(),
      'quotedTweet': quotedTweet?.toJson(),
    };
  }

  factory Tweet.fromJson(Map<String, dynamic> json) {
    return Tweet(
      id: json['id'],
      author: User.fromJson(json['author']),
      content: json['content'],
      mediaUrls: List<String>.from(json['mediaUrls'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      likes: json['likes'] ?? 0,
      retweets: json['retweets'] ?? 0,
      replies: json['replies'] ?? 0,
      views: json['views'] ?? 0,
      isLiked: json['isLiked'] ?? false,
      isRetweeted: json['isRetweeted'] ?? false,
      isBookmarked: json['isBookmarked'] ?? false,
      replyTo: json['replyTo'] != null ? Tweet.fromJson(json['replyTo']) : null,
      quotedTweet: json['quotedTweet'] != null ? Tweet.fromJson(json['quotedTweet']) : null,
    );
  }

  Tweet copyWith({
    String? id,
    User? author,
    String? content,
    List<String>? mediaUrls,
    DateTime? createdAt,
    int? likes,
    int? retweets,
    int? replies,
    int? views,
    bool? isLiked,
    bool? isRetweeted,
    bool? isBookmarked,
    Tweet? replyTo,
    Tweet? quotedTweet,
  }) {
    return Tweet(
      id: id ?? this.id,
      author: author ?? this.author,
      content: content ?? this.content,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      retweets: retweets ?? this.retweets,
      replies: replies ?? this.replies,
      views: views ?? this.views,
      isLiked: isLiked ?? this.isLiked,
      isRetweeted: isRetweeted ?? this.isRetweeted,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      replyTo: replyTo ?? this.replyTo,
      quotedTweet: quotedTweet ?? this.quotedTweet,
    );
  }
}
