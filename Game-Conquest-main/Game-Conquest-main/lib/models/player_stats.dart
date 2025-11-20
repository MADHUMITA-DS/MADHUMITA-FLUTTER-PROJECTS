import '../models/game_model.dart';
import '../models/leaderboard_entry.dart';

class GameStats {
  final String gameId;
  final int highScore;
  final int gamesPlayed;
  final int wins;
  final int losses;

  const GameStats({
    required this.gameId,
    required this.highScore,
    required this.gamesPlayed,
    required this.wins,
    required this.losses,
  });
}

class PlayerStats {
  final String playerId;
  final String username;
  final int totalPoints;
  final List<GameStats> gameStats;

  const PlayerStats({
    required this.playerId,
    required this.username,
    required this.totalPoints,
    required this.gameStats,
  });
}