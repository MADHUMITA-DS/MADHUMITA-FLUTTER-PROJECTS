import 'package:flutter/material.dart';
import 'game_card.dart';

class GameChallengesSection extends StatelessWidget {
  const GameChallengesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final games = [
  {
    "title": "Tic-Tac-Toe",
    "description": "Classic X and O game against AI.",
    "difficulty": "Easy",
    "algorithm": "Minimax",
    "isAvailable": true,
    "color": Colors.blue,
    "route": "/tic_tac_toe"   // <-- matches main.dart
  },
  {
    "title": "Snake vs AI",
    "description": "Control the snake and beat the AI!",
    "difficulty": "Medium",
    "algorithm": "A* Pathfinding",
    "isAvailable": true,
    "color": Colors.green,
    "route": "/snake"          // <-- matches main.dart
  },
  {
    "title": "Connect Four",
    "description": "Line up 4 discs vertically, horizontally or diagonally.",
    "difficulty": "Medium",
    "algorithm": "Minimax",
    "isAvailable": true,
    "color": Colors.red,
    "route": "/connect_four"   // <-- matches main.dart
  },
  {
    "title": "Racing Bot",
    "description": "Race your bot on challenging tracks.",
    "difficulty": "Hard",
    "algorithm": "Genetic Algorithm",
    "isAvailable": true,
    "color": Colors.orange,
    "route": "/racing"         // <-- matches main.dart
  },
  {
    "title": "2048 Battle",
    "description": "Combine tiles to reach 2048 faster than AI.",
    "difficulty": "Medium",
    "algorithm": "Expectimax",
    "isAvailable": true,
    "color": Colors.purple,
    "route": "/game_2048"      // <-- matches main.dart
  },
  {
    "title": "Sudoku Solver",
    "description": "Solve Sudoku puzzles quickly.",
    "difficulty": "Easy",
    "algorithm": "Backtracking",
    "isAvailable": true,
    "color": Colors.cyan,
    "route": "/sudoku"         // <-- matches main.dart
  },
  {
    "title": "Wordle AI",
    "description": "Guess the word with AI hints.",
    "difficulty": "Medium",
    "algorithm": "Heuristic Search",
    "isAvailable": true,
    "color": Colors.teal,
    "route": "/wordle"         // <-- matches main.dart
  },
  {
    "title": "Ro Pa Sci",
    "description": "Beat the AI in classic RPS game.",
    "difficulty": "Easy",
    "algorithm": "Random AI",
    "isAvailable": true,
    "color": Colors.brown,
    "route": "/rps"            // <-- matches main.dart
  },
];

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = 2;
        double width = constraints.maxWidth;

        if (width > 1200) crossAxisCount = 4;
        else if (width > 800) crossAxisCount = 3;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: games.length,
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (context, index) {
            final game = games[index];
            return GameCard(
              title: game['title'] as String,
              description: game['description'] as String,
              difficulty: game['difficulty'] as String,
              algorithm: game['algorithm'] as String,
              isAvailable: game['isAvailable'] as bool,
              color: game['color'] as Color,
              route: game['route'] as String,
            );
          },
        );
      },
    );
  }
}
