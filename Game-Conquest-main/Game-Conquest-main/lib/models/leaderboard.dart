class LeaderboardEntry {
  final int rank;
  final String playerId;
  final String username;
  final String avatar;
  final int score;
  final int wins;
  final int totalGames;
  final double winRate;
  final String badge;

  const LeaderboardEntry({
    required this.rank,
    required this.playerId,
    required this.username,
    required this.avatar,
    required this.score,
    required this.wins,
    required this.totalGames,
    required this.winRate,
    required this.badge,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: json['rank'],
      playerId: json['playerId'],
      username: json['username'],
      avatar: json['avatar'] ?? '',
      score: json['score'],
      wins: json['wins'],
      totalGames: json['totalGames'],
      winRate: json['winRate']?.toDouble() ?? 0.0,
      badge: json['badge'] ?? '',
    );
  }
}
