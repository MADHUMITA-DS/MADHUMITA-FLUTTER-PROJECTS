import '../models/game_model.dart';

class GameData {
  static List<GameModel> getAllGames() {
    return [
      const GameModel(
        id: 'tic_tac_toe',
        title: 'Tic-Tac-Toe',
        description: 'Classic strategy game vs Minimax-based AI bot',
        difficulty: 'Easy',
        algorithm: 'Minimax Algorithm',
        isAvailable: true,
        color: GameColor.green,
        category: 'board',
        playerCount: 1,
        rating: 4.8,
      ),
      const GameModel(
        id: 'snake',
        title: 'Snake vs AI',
        description: 'Control your snake while AI controls a rival snake',
        difficulty: 'Medium',
        algorithm: 'Path-Finding AI',
        isAvailable: true,
        color: GameColor.green,
        category: 'arcade',
        playerCount: 1,
        rating: 4.5,
      ),
      const GameModel(
        id: 'connect_four',
        title: 'Connect Four',
        description: 'Strategic board game with Alpha-beta pruning AI',
        difficulty: 'Medium',
        algorithm: 'Alpha-Beta Pruning',
        isAvailable: true,
        color: GameColor.red,
        category: 'board',
        playerCount: 1,
        rating: 4.7,
      ),
      const GameModel(
        id: 'racing',
        title: 'Racing Bot',
        description: 'Top-view racing game against obstacle-avoiding AI',
        difficulty: 'Medium',
        algorithm: 'Physics Engine',
        isAvailable: true,
        color: GameColor.red,
        category: 'simulation',
        playerCount: 1,
        rating: 4.6,
      ),
      const GameModel(
        id: 'game_2048',
        title: '2048 Battle',
        description: 'Compete with AI to achieve the highest score',
        difficulty: 'Hard',
        algorithm: 'Score Optimization',
        isAvailable: true,
        color: GameColor.orange,
        category: 'puzzle',
        playerCount: 1,
        rating: 4.9,
      ),
      const GameModel(
        id: 'sudoku',
        title: 'Sudoku Solver',
        description: 'Watch AI solve puzzles vs your solving speed',
        difficulty: 'Hard',
        algorithm: 'Constraint Solving',
        isAvailable: true,
        color: GameColor.orange,
        category: 'puzzle',
        playerCount: 1,
        rating: 4.8,
      ),
      const GameModel(
        id: 'wordle',
        title: 'Wordle AI',
        description: 'AI tries to guess words from dictionary vs you',
        difficulty: 'Medium',
        algorithm: 'NLP Processing',
        isAvailable: true,
        color: GameColor.purple,
        category: 'word',
        playerCount: 1,
        rating: 4.7,
      ),
      const GameModel(
        id: 'rps',
        title: 'Rock Paper Scissors',
        description: 'AI uses pattern recognition to predict your moves',
        difficulty: 'Easy',
        algorithm: 'Pattern Recognition',
        isAvailable: true,
        color: GameColor.green,
        category: 'classic',
        playerCount: 1,
        rating: 4.5,
      ),
    ];
  }

  static List<GameModel> getAvailableGames() {
    return getAllGames().where((game) => game.isAvailable).toList();
  }

  static List<GameModel> getGamesByCategory(String category) {
    return getAllGames().where((game) => game.category == category).toList();
  }

  static GameModel? getGameById(String id) {
    try {
      return getAllGames().firstWhere((game) => game.id == id);
    } catch (e) {
      return null;
    }
  }
}