import '../models/player_stats.dart';
import '../models/leaderboard_entry.dart';
import '../models/game_model.dart';

class MockData {
  static PlayerStats getMockPlayerStats() {
    return const PlayerStats(
      playerId: 'player123',
      username: 'GameMaster',
      totalPoints: 1542,
      gameStats: [
        GameStats(
          gameId: 'tic_tac_toe',
          highScore: 1,
          gamesPlayed: 12,
          wins: 8,
          losses: 4,
        ),
        GameStats(
          gameId: 'snake',
          highScore: 342,
          gamesPlayed: 25,
          wins: 15,
          losses: 10,
        ),
      ],
    );
  }

  static List<LeaderboardEntry> getMockLeaderboard() {
    return [
      const LeaderboardEntry(
        playerId: 'player1',
        username: 'ProGamerX',
        ranking: 1,
        score: 9875,
        rating: 1850,
        avatarUrl: 'assets/images/avatars/avatar_1.png',
      ),
      const LeaderboardEntry(
        playerId: 'player2',
        username: 'AI_Challenger',
        ranking: 2,
        score: 9541,
        rating: 1780,
        avatarUrl: 'assets/images/avatars/avatar_2.png',
      ),
      const LeaderboardEntry(
        playerId: 'player3',
        username: 'FlutterDev',
        ranking: 3,
        score: 9210,
        rating: 1690,
        avatarUrl: 'assets/images/avatars/avatar_3.png',
      ),
      const LeaderboardEntry(
        playerId: 'player4',
        username: 'CodingHero',
        ranking: 4,
        score: 8890,
        rating: 1640,
        avatarUrl: 'assets/images/avatars/avatar_4.png',
      ),
      const LeaderboardEntry(
        playerId: 'player5',
        username: 'MobileMaster',
        ranking: 5,
        score: 8750,
        rating: 1620,
        avatarUrl: 'assets/images/avatars/avatar_5.png',
      ),
    ];
  }
}