import 'package:flutter/material.dart';
import 'dart:ui';

class GameCard extends StatelessWidget {
  final String title;
  final String description;
  final String difficulty;
  final String algorithm;
  final bool isAvailable;
  final Color color;
  final String route;

  const GameCard({
    super.key,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.algorithm,
    required this.isAvailable,
    required this.color,
    required this.route,
  });

  Color get _difficultyColor {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return const Color(0xFF50C878);
      case 'medium':
        return const Color(0xFFF39C12);
      case 'hard':
        return const Color(0xFFE74C3C);
      default:
        return const Color(0xFF8A9BB8);
    }
  }

  String _getGameImagePath() {
    switch (title.toLowerCase()) {
      case 'tic-tac-toe':
        return 'assets/images/games/tictactoe.png';
      case 'snake vs ai':
        return 'assets/images/games/snake.png';
      case 'connect four':
        return 'assets/images/games/connect_four.png';
      case 'racing bot':
        return 'assets/images/games/racing.png';
      case '2048 battle':
        return 'assets/images/games/2048.png';
      case 'sudoku solver':
        return 'assets/images/games/sudoku.png';
      case 'wordle ai':
        return 'assets/images/games/wordle.png';
      case 'ro pa sci':
        return 'assets/images/games/rps.png';
      default:
        return 'assets/images/games/default.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.05),
            Colors.white.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.all(16),
           child: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    // Top Row: Icon + Coming Soon
    Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Image.asset(
            _getGameImagePath(),
            width: 40,
            height: 40,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 8),
        if (!isAvailable)
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF8A9BB8).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Coming Soon',
                style: TextStyle(
                  color: Color(0xFF8A9BB8),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
      ],
    ),
    const SizedBox(height: 12),

    // Title
    Text(
      title,
      style: const TextStyle(
          fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    const SizedBox(height: 6),

    // **Remove Flexible here**
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          description,
          style: const TextStyle(
              fontSize: 14, color: Color(0xFF8A9BB8), height: 1.4),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _difficultyColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  difficulty,
                  style: TextStyle(
                      color: _difficultyColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                algorithm,
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF8A9BB8)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isAvailable
                ? () => Navigator.pushNamed(context, route)
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: isAvailable
                  ? const Color(0xFF4A90E2)
                  : const Color(0xFF2A2A2A),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25)),
              elevation: 4,
            ),
            child: Text(
              isAvailable ? 'Play Game' : 'Coming Soon',
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    ),
  ],
),

          ),
        ),
      ),
    );
  }
}
