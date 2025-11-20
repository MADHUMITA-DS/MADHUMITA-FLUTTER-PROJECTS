import 'package:flutter/material.dart';
import '../widgets/animated_background.dart';

class AllGamesPage extends StatelessWidget {
  const AllGamesPage({super.key});

  final List<Map<String, dynamic>> games = const [
    {"title": "Tic Tac Toe", "route": "/tic_tac_toe", "icon": Icons.close},
    {"title": "Snake Game", "route": "/snake", "icon": Icons.games},
    {"title": "2048", "route": "/game_2048", "icon": Icons.grid_4x4},
    {"title": "Sudoku", "route": "/sudoku", "icon": Icons.grid_on},
    {"title": "Wordle", "route": "/wordle", "icon": Icons.text_fields},
    {"title": "Rock Paper Scissors", "route": "/rps", "icon": Icons.pan_tool},
    {"title": "Connect Four", "route": "/connect_four", "icon": Icons.view_column},
    {"title": "Racing Bot", "route": "/racing", "icon": Icons.directions_car},
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Games'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  'All Games',
                  style: TextStyle(
                    fontSize: screenWidth < 360 ? 24 : 32,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4A90E2),
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  'Explore our full collection of AI-powered challenges.',
                  style: TextStyle(
                    fontSize: screenWidth < 360 ? 14 : 16,
                    color: const Color(0xFF8A9BB8),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),

                // Game List
                Expanded(
                  child: ListView.separated(
                    itemCount: games.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 12), // spacing instead of divider
                    itemBuilder: (context, index) {
                      final game = games[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: Icon(game["icon"], color: Colors.white),
                          title: Text(
                            game["title"],
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4A90E2),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pushNamed(context, game["route"]);
                            },
                            child: const Text(
                              "Play",
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
