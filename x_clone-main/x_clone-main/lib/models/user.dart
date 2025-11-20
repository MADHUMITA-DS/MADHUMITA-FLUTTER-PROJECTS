class User {
  final String id;
  final String username;
  final String displayName;
  final String email;
  final String? bio;
  final String? profileImageUrl;
  final String? coverImageUrl;
  final int followers;
  final int following;
  final DateTime createdAt;
  final bool isVerified;

  User({
    required this.id,
    required this.username,
    required this.displayName,
    required this.email,
    this.bio,
    this.profileImageUrl,
    this.coverImageUrl,
    this.followers = 0,
    this.following = 0,
    DateTime? createdAt,
    this.isVerified = false,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'displayName': displayName,
      'email': email,
      'bio': bio,
      'profileImageUrl': profileImageUrl,
      'coverImageUrl': coverImageUrl,
      'followers': followers,
      'following': following,
      'createdAt': createdAt.toIso8601String(),
      'isVerified': isVerified,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      displayName: json['displayName'],
      email: json['email'],
      bio: json['bio'],
      profileImageUrl: json['profileImageUrl'],
      coverImageUrl: json['coverImageUrl'],
      followers: json['followers'] ?? 0,
      following: json['following'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
      isVerified: json['isVerified'] ?? false,
    );
  }

  User copyWith({
    String? id,
    String? username,
    String? displayName,
    String? email,
    String? bio,
    String? profileImageUrl,
    String? coverImageUrl,
    int? followers,
    int? following,
    DateTime? createdAt,
    bool? isVerified,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      createdAt: createdAt ?? this.createdAt,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
