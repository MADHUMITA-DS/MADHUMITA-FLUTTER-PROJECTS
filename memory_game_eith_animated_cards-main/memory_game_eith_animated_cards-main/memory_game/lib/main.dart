import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';
import 'package:lottie/lottie.dart';
import 'provider.dart';
import 'animated_background.dart';
import 'achievements_screen.dart';
import 'chat_screen.dart';
import 'settings_screen.dart';
import 'multiplayer_screen.dart';
import 'card_animation.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameSettings()),
        ChangeNotifierProvider(create: (_) => Achievements()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: const MemoryGameApp(),
    ),
  );
}

class MemoryGameApp extends StatelessWidget {
  const MemoryGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = Provider.of<GameSettings>(context);
    return MaterialApp(
      title: 'Echo Memory',
      theme: ThemeData(
        brightness: gs.isDarkMode ? Brightness.dark : Brightness.light,
        primarySwatch: Colors.deepPurple,
        useMaterial3: false,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = Provider.of<GameSettings>(context, listen: false);
    gs.checkConnection();

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  const Text(
                    'Echo Memory',
                    style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Consumer<GameSettings>(
                    builder: (_, s, __) => Text(
                      s.isOnline ? '🌐 Online Mode' : '📴 Offline Mode',
                      style: TextStyle(
                        color: s.isOnline
                            ? Colors.greenAccent
                            : Colors.redAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Choose Difficulty',
                    style: TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 12),
                  _diffColumn(context),
                  const SizedBox(height: 20),
                  const Text(
                    'Quick Actions',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  _iconActions(context),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LevelSelectionScreen(
                            difficulty: GameDifficulty.easy,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Playing'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _diffColumn(BuildContext context) => Column(
    children: [
      _difficultyButton(context, 'Easy', GameDifficulty.easy),
      const SizedBox(height: 10),
      _difficultyButton(context, 'Medium', GameDifficulty.medium),
      const SizedBox(height: 10),
      _difficultyButton(context, 'Hard', GameDifficulty.hard),
      const SizedBox(height: 10),
      _difficultyButton(context, 'Advanced', GameDifficulty.advanced),
    ],
  );

  Widget _difficultyButton(
    BuildContext context,
    String label,
    GameDifficulty diff,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LevelSelectionScreen(difficulty: diff),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  Widget _iconActions(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconButton(
        icon: const Icon(Icons.emoji_events_outlined, size: 32),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AchievementsScreen()),
        ),
        tooltip: 'Achievements',
      ),
      const SizedBox(width: 18),
      IconButton(
        icon: const Icon(Icons.chat_bubble_outline, size: 32),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ChatScreen()),
        ),
        tooltip: 'Chat',
      ),
      const SizedBox(width: 18),
      IconButton(
        icon: const Icon(Icons.settings, size: 32),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        ),
        tooltip: 'Settings',
      ),
    ],
  );
}

class LevelSelectionScreen extends StatelessWidget {
  final GameDifficulty difficulty;
  const LevelSelectionScreen({super.key, required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final ach = Provider.of<Achievements>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Select Level - ${difficultyName(difficulty)}'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          itemCount: 50,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _gridCountForWidth(
              MediaQuery.of(context).size.width,
            ),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.1,
          ),
          itemBuilder: (ctx, idx) {
            final level = idx + 1;
            final isCompleted = ach.isLevelCompleted(difficulty, level);
            final unlocked =
                level == 1 || ach.isLevelCompleted(difficulty, level - 1);
            return ElevatedButton(
              onPressed: unlocked
                  ? () => Navigator.push(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) =>
                            GameScreen(difficulty: difficulty, level: level),
                      ),
                    )
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: isCompleted
                    ? Colors.green
                    : (unlocked ? Colors.deepPurple : Colors.grey[700]),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isCompleted
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle, size: 24),
                        const SizedBox(height: 6),
                        Text('Level $level'),
                      ],
                    )
                  : Text('Level $level'),
            );
          },
        ),
      ),
    );
  }

  int _gridCountForWidth(double width) {
    if (width > 1100) return 8;
    if (width > 800) return 6;
    if (width > 600) return 5;
    if (width > 400) return 4;
    return 3;
  }
}

String difficultyName(GameDifficulty d) {
  switch (d) {
    case GameDifficulty.easy:
      return 'Easy';
    case GameDifficulty.medium:
      return 'Medium';
    case GameDifficulty.hard:
      return 'Hard';
    case GameDifficulty.advanced:
      return 'Advanced';
  }
}

class GameScreen extends StatefulWidget {
  final GameDifficulty difficulty;
  final int level;
  const GameScreen({super.key, required this.difficulty, required this.level});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<MemoryCard> cards;
  List<int> selected = [];
  int moves = 0;
  int pairs = 0;
  Timer? _timer;
  int timeLeft = 0;
  bool gameOver = false;
  bool gameWon = false;
  bool showConfetti = false;

  final AudioPlayer _bg = AudioPlayer();
  final AudioPlayer _fx = AudioPlayer();

  static const List<String> symbols = [
    '🌟',
    '🔮',
    '⚡',
    '🌙',
    '✨',
    '🦋',
    '🌸',
    '🍀',
    '🎨',
    '🎵',
    '🎯',
    '🌺',
    '🔥',
    '❄',
    '🌈',
    '🌍',
    '🪐',
    '☀',
    '🍎',
    '🍉',
    '🍇',
    '🍓',
    '🍒',
    '🥝',
    '🍋',
  ];

  @override
  void initState() {
    super.initState();
    _initGame();
    _startMusicIfNeeded();
    Future.microtask(
      () => Provider.of<Achievements>(context, listen: false).loadProgress(),
    );
  }

  void _startMusicIfNeeded() async {
    final gs = Provider.of<GameSettings>(context, listen: false);
    if (gs.musicOn) {
      try {
        await _bg.setReleaseMode(ReleaseMode.loop);
        await _bg.play(AssetSource('audio/bg_music.mp3'));
      } catch (_) {}
    }
  }

  void _initGame() {
    int basePairs;
    int baseTime;
    switch (widget.difficulty) {
      case GameDifficulty.easy:
        basePairs = 4;
        baseTime = 60;
        break;
      case GameDifficulty.medium:
        basePairs = 6;
        baseTime = 90;
        break;
      case GameDifficulty.hard:
        basePairs = 10;
        baseTime = 150;
        break;
      case GameDifficulty.advanced:
        basePairs = 12;
        baseTime = 200;
        break;
    }
    final pairCount = (basePairs + (widget.level ~/ 3)).clamp(4, 18);
    timeLeft = (baseTime - widget.level).clamp(20, 600);
    cards = _generateCards(pairCount);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (timeLeft <= 0) {
        _endGame(false);
        t.cancel();
      } else {
        setState(() => timeLeft--);
      }
    });
  }

  List<MemoryCard> _generateCards(int pairs) {
    final list = <MemoryCard>[];
    final s = List<String>.from(symbols)..shuffle();
    for (int i = 0; i < pairs; i++) {
      list.add(MemoryCard(id: i * 2, symbol: s[i]));
      list.add(MemoryCard(id: i * 2 + 1, symbol: s[i]));
    }
    list.shuffle(Random());
    return list;
  }

  void _onTapCard(int index) {
    if (gameOver || cards[index].isFlipped || selected.length >= 2) return;
    setState(() {
      cards[index].isFlipped = true;
      selected.add(index);
    });
    _playFx('flip.mp3');
    if (selected.length == 2) {
      moves++;
      _checkMatch();
    }
  }

  void _checkMatch() {
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted || selected.length < 2) return;
      final a = selected[0], b = selected[1];
      if (cards[a].symbol == cards[b].symbol) {
        setState(() {
          cards[a].isMatched = true;
          cards[b].isMatched = true;
          pairs++;
        });
        _playFx('match.mp3');
        if (pairs == cards.length ~/ 2) _endGame(true);
      } else {
        final gs = Provider.of<GameSettings>(context, listen: false);
        if (gs.vibrationOn) Vibration.vibrate(duration: 180);
        setState(() {
          cards[a].isFlipped = false;
          cards[b].isFlipped = false;
        });
      }
      setState(() => selected.clear());
    });
  }

  void _endGame(bool won) {
    if (!mounted) return;
    _timer?.cancel();
    setState(() {
      gameOver = true;
      gameWon = won;
    });

    if (won) {
      _playFx('win.mp3');
      Provider.of<Achievements>(
        context,
        listen: false,
      ).addCompleted(widget.difficulty, widget.level, moves, pairs);
      setState(() => showConfetti = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() => showConfetti = false);
        }
      });
    } else {
      final gs = Provider.of<GameSettings>(context, listen: false);
      if (gs.vibrationOn) Vibration.vibrate(duration: 500);
    }
  }

  void _playFx(String name) async {
    final gs = Provider.of<GameSettings>(context, listen: false);
    if (!gs.musicOn) return;
    try {
      await _fx.play(AssetSource('audio/$name'));
    } catch (_) {}
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      moves = 0;
      pairs = 0;
      selected.clear();
      gameOver = false;
      gameWon = false;
      showConfetti = false;
      cards.clear();
      _initGame();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bg.dispose();
    _fx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxis = _gridForWidth(width, cards.length);

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back),
                        ),
                        Column(
                          children: [
                            Text('Time: ${_formatTime(timeLeft)}'),
                            Text(
                              'Moves: $moves  •  Pairs: $pairs/${cards.length ~/ 2}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: _reset,
                              icon: const Icon(Icons.refresh),
                            ),
                            IconButton(
                              onPressed: () {
                                final gs = Provider.of<GameSettings>(
                                  context,
                                  listen: false,
                                );
                                if (gs.isOnline) {
                                  _showPlayModeDialog(context);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Offline: Single player only',
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.person),
                              tooltip: 'Play mode',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: cards.isNotEmpty
                          ? GridView.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxis,
                                    childAspectRatio: 1,
                                    mainAxisSpacing: 8,
                                    crossAxisSpacing: 8,
                                  ),
                              itemCount: cards.length,
                              itemBuilder: (ctx, i) => _cardWidget(i),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                  if (gameOver) _buildGameOverActions(context),
                ],
              ),
              if (showConfetti)
                Positioned.fill(
                  child: Center(
                    child: Lottie.asset(
                      'assets/animations/confetti.json',
                      repeat: false,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardWidget(int index) {
    final card = cards[index];
    return AnimatedCard(
      isFlipped: card.isFlipped || card.isMatched,
      onTap: () => _onTapCard(index),
      child: _buildCardFront(card.symbol),
    );
  }

  Widget _buildCardFront(String symbol) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: const LinearGradient(
          colors: [Colors.deepPurpleAccent, Colors.purple],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(child: Text(symbol, style: const TextStyle(fontSize: 28))),
    );
  }

  Widget _buildGameOverActions(BuildContext ctx) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepPurple),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            gameWon ? '🎉 Level Completed!' : '⏰ Time\'s Up!',
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            gameWon ? 'Moves: $moves' : 'Try again to beat the level',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Home'),
              ),
              if (gameWon)
                ElevatedButton(
                  onPressed: () {
                    final next = widget.level + 1;
                    Navigator.pop(ctx);
                    Navigator.push(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) => GameScreen(
                          difficulty: widget.difficulty,
                          level: next,
                        ),
                      ),
                    );
                  },
                  child: const Text('Next Level'),
                ),
              ElevatedButton(onPressed: _reset, child: const Text('Retry')),
            ],
          ),
        ],
      ),
    );
  }

  void _showPlayModeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Play Mode'),
        content: const Text(
          'Would you like to switch to Multiplayer mode?\n'
          'You can invite a friend to play together!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MultiplayerScreen()),
              );
            },
            child: const Text('Go Multiplayer'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  int _gridForWidth(double width, int cardCount) {
    if (width > 1200) return 8;
    if (width > 900) return 6;
    if (width > 600) return 5;
    if (width > 400) return 4;
    return 3;
  }
}

class MemoryCard {
  final int id;
  final String symbol;
  bool isFlipped;
  bool isMatched;

  MemoryCard({
    required this.id,
    required this.symbol,
    this.isFlipped = false,
    this.isMatched = false,
  });
}
