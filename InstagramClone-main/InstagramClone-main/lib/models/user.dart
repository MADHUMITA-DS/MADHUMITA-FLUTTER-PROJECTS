class User {
  final String id;
  final String username;
  final String name;
  final String profileImageUrl;
  final String bio;
  final int followers;
  final int following;
  final int posts;

  User({
    required this.id,
    required this.username,
    required this.name,
    required this.profileImageUrl,
    required this.bio,
    required this.followers,
    required this.following,
    required this.posts,
  });
}
