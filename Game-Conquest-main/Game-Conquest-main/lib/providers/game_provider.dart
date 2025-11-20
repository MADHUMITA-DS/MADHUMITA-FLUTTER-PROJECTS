import 'package:flutter/foundation.dart';
import '../models/game_model.dart';
import '../models/player_stats.dart';
import '../services/game_service.dart';
import '../models/leaderboard_entry.dart';

class GameProvider extends ChangeNotifier {
  final GameService _gameService = GameService();
  
  List<GameModel> _games = [];
  List<GameModel> _availableGames = [];
  PlayerStats? _playerStats;
  List<LeaderboardEntry> _leaderboard = [];
  GameModel? _selectedGame;
  
  bool _isLoading = false;
  String? _error;
  
  // Getters
  List<GameModel> get games => _games;
  List<GameModel> get availableGames => _availableGames;
  PlayerStats? get playerStats => _playerStats;
  List<LeaderboardEntry> get leaderboard => _leaderboard;
  GameModel? get selectedGame => _selectedGame;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Load all games
  Future<void> loadGames() async {
    _setLoading(true);
    _setError(null);
    
    try {
      _games = await _gameService.fetchAllGames();
      _availableGames = _games.where((game) => game.isAvailable).toList();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load games: $e');
    } finally {
      _setLoading(false);
    }
  }
  
  // Load player statistics
  Future<void> loadPlayerStats(String playerId) async {
    _setLoading(true);
    _setError(null);
    
    try {
      _playerStats = await _gameService.fetchPlayerStats(playerId);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load player stats: $e');
    } finally {
      _setLoading(false);
    }
  }
  
  // Load leaderboard
  Future<void> loadLeaderboard() async {
    _setLoading(true);
    _setError(null);
    
    try {
      _leaderboard = await _gameService.fetchLeaderboard();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load leaderboard: $e');
    } finally {
      _setLoading(false);
    }
  }
  
  // Select a game
  void selectGame(GameModel game) {
    _selectedGame = game;
    notifyListeners();
  }
  
  // Start a game
  Future<bool> startGame(String gameId) async {
    _setLoading(true);
    _setError(null);
    
    try {
      final success = await _gameService.startGame(gameId);
      if (success) {
        final game = _games.firstWhere((g) => g.id == gameId);
        _selectedGame = game;
      }
      notifyListeners();
      return success;
    } catch (e) {
      _setError('Failed to start game: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  // Filter games by category
  List<GameModel> getGamesByCategory(String category) {
    return _games.where((game) => game.category == category).toList();
  }
  
  // Filter games by difficulty
  List<GameModel> getGamesByDifficulty(String difficulty) {
    return _games.where((game) => game.difficulty == difficulty).toList();
  }
  
  // Search games
  List<GameModel> searchGames(String query) {
    if (query.isEmpty) return _games;
    
    final lowercaseQuery = query.toLowerCase();
    return _games.where((game) {
      return game.title.toLowerCase().contains(lowercaseQuery) ||
             game.description.toLowerCase().contains(lowercaseQuery) ||
             game.category.toLowerCase().contains(lowercaseQuery) ||
             game.algorithm.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }
  
  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }
  
  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}