import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import your provider
import 'providers/game_provider.dart';

// Import your actual game screens
import 'screens/home_screen.dart';
import 'screens/leaderboard_screen.dart';
import 'screens/all_games_screen.dart';
import 'screens/games/tic_tac_toe_screen.dart';
import 'screens/games/snake_game_screen.dart';
import 'screens/games/game_2048_screen.dart';
import 'screens/games/sudoku_screen.dart';
import 'screens/games/wordle_screen.dart';
import 'screens/games/rock_paper_scissors_screen.dart';
import 'screens/games/connect_four_screen.dart';
import 'screens/games/racing_bot_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()),
      ],
      child: const GameConquestApp(),
    ),
  );
}

class GameConquestApp extends StatelessWidget {
  const GameConquestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GameConquest',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0E1A),
        fontFamily: 'Inter',
      ),
      debugShowCheckedModeBanner: false,
      routes: {
        '/': (context) => const GameConquestHomePage(),   // home screen
        '/leaderboard': (context) => const LeaderboardScreen(),
        '/games': (context) => const AllGamesPage(),      // ✅ fixed with GridView (no overflow)
        '/tic_tac_toe': (context) => const TicTacToeScreen(),
        '/snake': (context) => const SnakeGameScreen(),
        '/game_2048': (context) => const Game2048Screen(),
        '/sudoku': (context) => const SudokuScreen(),
        '/wordle': (context) => const WordleScreen(),
        '/rps': (context) => const RockPaperScissorsScreen(),
        '/connect_four': (context) => const ConnectFourPage(),
        '/racing': (context) => RacingBotScreen(),
      },
      initialRoute: '/',
    );
  }
}

// ------------------------------------------------------------
// FALLBACK PAGE (only used if LeaderboardScreen fails)
// ------------------------------------------------------------
class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const Center(
        child: Text(
          'Leaderboard Page\n(Replace with actual LeaderboardScreen)',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
    );
  }
}
