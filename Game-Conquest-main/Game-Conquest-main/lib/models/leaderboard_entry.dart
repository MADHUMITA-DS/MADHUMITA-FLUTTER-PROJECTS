class LeaderboardEntry {
  final String playerId;
  final String username;
  final int score;
  final int ranking;
  final int rating;
  final String avatarUrl;

  const LeaderboardEntry({
    required this.playerId,
    required this.username,
    required this.score,
    required this.ranking,
    required this.rating,
    required this.avatarUrl,
  });
}