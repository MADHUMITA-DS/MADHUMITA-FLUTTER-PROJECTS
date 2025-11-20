import 'dart:math';
import '../models/game_model.dart';
import '../models/leaderboard_entry.dart';
import '../models/player_stats.dart';
import '../data/game_data.dart';
import '../data/mock_data.dart';

class GameService {
  static const String _baseUrl = 'https://api.gameconquest.com';
  
  // Simulated API calls for demo purposes
  Future<List<GameModel>> fetchAvailableGames() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));
    
    // In real app, this would be an HTTP call using _baseUrl
    // For now, return mock data
    return GameData.getAvailableGames();
  }
  
  Future<List<GameModel>> fetchAllGames() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return GameData.getAllGames();
  }
  
  Future<GameModel?> fetchGameById(String gameId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return GameData.getGameById(gameId);
  }
  
  Future<PlayerStats> fetchPlayerStats(String playerId) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return MockData.getMockPlayerStats();
  }
  
  Future<List<LeaderboardEntry>> fetchLeaderboard({int limit = 50}) async {
    await Future.delayed(const Duration(milliseconds: 700));
    return MockData.getMockLeaderboard();
  }
  
  Future<bool> startGame(String gameId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    
    // Simulate game start logic
    final game = GameData.getGameById(gameId);
    if (game == null || !game.isAvailable) {
      return false;
    }
    
    // In a real app, this would initialize a game session
    return true;
  }
  
  Future<Map<String, dynamic>> submitGameResult({
    required String gameId,
    required String playerId,
    required bool won,
    required int score,
    required Duration duration,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Simulate result submission
    return {
      'success': true,
      'newRating': Random().nextInt(100) + 1200,
      'pointsEarned': won ? Random().nextInt(50) + 20 : Random().nextInt(10) + 5,
      'newRank': Random().nextInt(1000) + 1,
    };
  }
}