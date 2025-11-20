import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'dart:async';
class Game2048Screen extends StatefulWidget {
  const Game2048Screen({super.key});

  @override
  State<Game2048Screen> createState() => _Game2048ScreenState();
}

class _Game2048ScreenState extends State<Game2048Screen> with TickerProviderStateMixin {
  late Game2048Controller _gameController;
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;
  
  Timer? _aiTimer;
  bool _isAiPlaying = false;
  int _playerScore = 0;
  int _aiScore = 0;
  bool _gameStarted = false;

  @override
  void initState() {
    super.initState();
    _gameController = Game2048Controller();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _slideAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOut),
    );
    
    _scaleAnimation = Tween<double>(begin: 1, end: 1.1).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
    
    _gameController.addListener(_onGameStateChanged);
    _initializeGame();
  }

  void _initializeGame() {
    _gameController.initializeGame();
    setState(() {
      _playerScore = 0;
      _aiScore = 0;
      _gameStarted = false;
    });
  }

  void _onGameStateChanged() {
    setState(() {
      _playerScore = _gameController.score;
    });
    
    if (_gameController.hasNewTile) {
      _scaleController.forward().then((_) {
        _scaleController.reverse();
      });
    }
    
    _slideController.forward().then((_) {
      _slideController.reset();
    });
  }

  void _startAiGame() {
    if (_isAiPlaying) return;
    
    setState(() {
      _isAiPlaying = true;
      _gameStarted = true;
    });
    
    _aiTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (!_gameController.canMove()) {
        _stopAiGame();
        return;
      }
      
      final aiMove = _getAiMove();
      if (aiMove != null) {
        _gameController.move(aiMove);
        setState(() {
          _aiScore = _gameController.score;
        });
      }
    });
  }

  void _stopAiGame() {
    _aiTimer?.cancel();
    setState(() {
      _isAiPlaying = false;
    });
  }

  Direction? _getAiMove() {
    // Simple AI strategy: prefer moves that create the most merges
    int bestScore = -1;
    Direction? bestMove;
    
    for (Direction direction in Direction.values) {
      final testController = Game2048Controller.fromState(_gameController);
      if (testController.move(direction)) {
        int moveScore = testController.score - _gameController.score;
        moveScore += _evaluateBoard(testController.board);
        
        if (moveScore > bestScore) {
          bestScore = moveScore;
          bestMove = direction;
        }
      }
    }
    
    return bestMove;
  }

  int _evaluateBoard(List<List<int>> board) {
    int score = 0;
    
    // Prefer keeping larger numbers in corners
    score += board[0][0] * 4;
    score += board[0][3] * 3;
    score += board[3][0] * 3;
    score += board[3][3] * 2;
    
    // Prefer monotonic rows/columns
    for (int i = 0; i < 4; i++) {
      bool rowIncreasing = true, rowDecreasing = true;
      bool colIncreasing = true, colDecreasing = true;
      
      for (int j = 0; j < 3; j++) {
        if (board[i][j] > board[i][j + 1]) rowIncreasing = false;
        if (board[i][j] < board[i][j + 1]) rowDecreasing = false;
        if (board[j][i] > board[j + 1][i]) colIncreasing = false;
        if (board[j][i] < board[j + 1][i]) colDecreasing = false;
      }
      
      if (rowIncreasing || rowDecreasing) score += 50;
      if (colIncreasing || colDecreasing) score += 50;
    }
    
    return score;
  }

  void _handleSwipe(Direction direction) {
    if (_isAiPlaying) return;
    
    if (!_gameStarted) {
      setState(() {
        _gameStarted = true;
      });
    }
    
    _gameController.move(direction);
  }

  @override
  void dispose() {
    _aiTimer?.cancel();
    _slideController.dispose();
    _scaleController.dispose();
    _gameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('2048 Battle'),
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(_isAiPlaying ? Icons.pause : Icons.play_arrow),
            onPressed: _isAiPlaying ? _stopAiGame : _startAiGame,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _stopAiGame();
              _initializeGame();
            },
          ),
        ],
      ),
      body: AnimatedBackground2048(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Score Section
                Row(
                  children: [
                    Expanded(
                      child: _buildScoreCard(
                        'Your Score',
                        _playerScore,
                        const Color(0xFF4A90E2),
                        Icons.person,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildScoreCard(
                        'AI Score',
                        _aiScore,
                        const Color(0xFFE74C3C),
                        Icons.smart_toy,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // Game Status
                if (!_gameStarted)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF50C878).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF50C878).withOpacity(0.3),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.swipe, color: Color(0xFF50C878)),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Swipe to move tiles. Combine same numbers to reach 2048!',
                            style: TextStyle(
                              color: Color(0xFF50C878),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                
                if (_isAiPlaying)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE74C3C).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE74C3C).withOpacity(0.3),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.smart_toy, color: Color(0xFFE74C3C)),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'AI is playing... Watch and learn!',
                            style: TextStyle(
                              color: Color(0xFFE74C3C),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 20),
                
                // Game Board
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: AnimatedBuilder(
                          animation: _slideAnimation,
                          builder: (context, child) {
                            return GestureDetector(
                              onPanEnd: (details) {
                                final velocity = details.velocity.pixelsPerSecond;
                                if (velocity.dx.abs() > velocity.dy.abs()) {
                                  if (velocity.dx > 0) {
                                    _handleSwipe(Direction.right);
                                  } else {
                                    _handleSwipe(Direction.left);
                                  }
                                } else {
                                  if (velocity.dy > 0) {
                                    _handleSwipe(Direction.down);
                                  } else {
                                    _handleSwipe(Direction.up);
                                  }
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.2),
                                  ),
                                ),
                                child: GridView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 4,
                                    crossAxisSpacing: 8,
                                    mainAxisSpacing: 8,
                                  ),
                                  itemCount: 16,
                                  itemBuilder: (context, index) {
                                    final row = index ~/ 4;
                                    final col = index % 4;
                                    final value = _gameController.board[row][col];
                                    
                                    return AnimatedBuilder(
                                      animation: _scaleAnimation,
                                      builder: (context, child) {
                                        final scale = _gameController.hasNewTile &&
                                            _gameController.newTilePosition?.x == col &&
                                            _gameController.newTilePosition?.y == row
                                            ? _scaleAnimation.value
                                            : 1.0;
                                        
                                        return Transform.scale(
                                          scale: scale,
                                          child: GameTile(value: value),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Control Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isAiPlaying ? _stopAiGame : _startAiGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isAiPlaying 
                            ? const Color(0xFFE74C3C) 
                            : const Color(0xFF50C878),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(_isAiPlaying ? Icons.pause : Icons.play_arrow),
                            const SizedBox(width: 8),
                            Text(_isAiPlaying ? 'Stop AI' : 'Start AI Battle'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: () {
                        _stopAiGame();
                        _initializeGame();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4A90E2),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Icon(Icons.refresh),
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

  Widget _buildScoreCard(String title, int score, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF8A9BB8),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            score.toString(),
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class GameTile extends StatelessWidget {
  final int value;

  const GameTile({super.key, required this.value});

  Color _getTileColor(int value) {
    switch (value) {
      case 0: return Colors.white.withOpacity(0.1);
      case 2: return const Color(0xFF4A90E2).withOpacity(0.3);
      case 4: return const Color(0xFF50C878).withOpacity(0.4);
      case 8: return const Color(0xFFF39C12).withOpacity(0.5);
      case 16: return const Color(0xFFE74C3C).withOpacity(0.6);
      case 32: return const Color(0xFF9B59B6).withOpacity(0.7);
      case 64: return const Color(0xFF1ABC9C).withOpacity(0.8);
      case 128: return const Color(0xFFE67E22);
      case 256: return const Color(0xFFE74C3C);
      case 512: return const Color(0xFF8E44AD);
      case 1024: return const Color(0xFF2ECC71);
      case 2048: return const Color(0xFFF1C40F);
      default: return const Color(0xFF34495E);
    }
  }

  Color _getTextColor(int value) {
    if (value == 0) return Colors.transparent;
    return value <= 4 ? const Color(0xFF2C3E50) : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _getTileColor(value),
        borderRadius: BorderRadius.circular(8),
        boxShadow: value > 0 ? [
          BoxShadow(
            color: _getTileColor(value).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ] : null,
      ),
      child: Center(
        child: value > 0
            ? Text(
                value.toString(),
                style: TextStyle(
                  fontSize: value < 100 ? 24 : value < 1000 ? 20 : 16,
                  fontWeight: FontWeight.bold,
                  color: _getTextColor(value),
                ),
              )
            : null,
      ),
    );
  }
}

enum Direction { up, down, left, right }

class Game2048Controller extends ChangeNotifier {
  late List<List<int>> board;
  int score = 0;
  bool hasNewTile = false;
  math.Point<int>? newTilePosition;
  final math.Random _random = math.Random();

  Game2048Controller() {
    initializeGame();
  }

  Game2048Controller.fromState(Game2048Controller other) {
    board = other.board.map((row) => List<int>.from(row)).toList();
    score = other.score;
    hasNewTile = false;
    newTilePosition = null;
  }

  void initializeGame() {
    board = List.generate(4, (_) => List.filled(4, 0));
    score = 0;
    hasNewTile = false;
    newTilePosition = null;
    _addRandomTile();
    _addRandomTile();
    notifyListeners();
  }

  void _addRandomTile() {
    final emptyCells = <math.Point<int>>[];
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (board[i][j] == 0) {
          emptyCells.add(math.Point(j, i));
        }
      }
    }

    if (emptyCells.isNotEmpty) {
      final randomCell = emptyCells[_random.nextInt(emptyCells.length)];
      final value = _random.nextDouble() < 0.9 ? 2 : 4;
      board[randomCell.y][randomCell.x] = value;
      newTilePosition = randomCell;
      hasNewTile = true;
    }
  }

  bool move(Direction direction) {
    hasNewTile = false;
    newTilePosition = null;
    
    bool moved = false;

    switch (direction) {
      case Direction.left:
        moved = _moveLeft();
        break;
      case Direction.right:
        moved = _moveRight();
        break;
      case Direction.up:
        moved = _moveUp();
        break;
      case Direction.down:
        moved = _moveDown();
        break;
    }

    if (moved) {
      _addRandomTile();
      notifyListeners();
    }

    return moved;
  }

  bool _moveLeft() {
    bool moved = false;
    for (int i = 0; i < 4; i++) {
      final row = board[i];
      final newRow = _processLine(row);
      if (!_listsEqual(row, newRow)) {
        moved = true;
        board[i] = newRow;
      }
    }
    return moved;
  }

  bool _moveRight() {
    bool moved = false;
    for (int i = 0; i < 4; i++) {
      final row = board[i].reversed.toList();
      final newRow = _processLine(row).reversed.toList();
      if (!_listsEqual(board[i], newRow)) {
        moved = true;
        board[i] = newRow;
      }
    }
    return moved;
  }

  bool _moveUp() {
    bool moved = false;
    for (int j = 0; j < 4; j++) {
      final column = [for (int i = 0; i < 4; i++) board[i][j]];
      final newColumn = _processLine(column);
      if (!_listsEqual(column, newColumn)) {
        moved = true;
        for (int i = 0; i < 4; i++) {
          board[i][j] = newColumn[i];
        }
      }
    }
    return moved;
  }

  bool _moveDown() {
    bool moved = false;
    for (int j = 0; j < 4; j++) {
      final column = [for (int i = 3; i >= 0; i--) board[i][j]];
      final newColumn = _processLine(column);
      if (!_listsEqual(column, newColumn)) {
        moved = true;
        for (int i = 0; i < 4; i++) {
          board[3 - i][j] = newColumn[i];
        }
      }
    }
    return moved;
  }

  List<int> _processLine(List<int> line) {
    // Remove zeros
    final nonZero = line.where((x) => x != 0).toList();
    final result = <int>[];

    int i = 0;
    while (i < nonZero.length) {
      if (i + 1 < nonZero.length && nonZero[i] == nonZero[i + 1]) {
        // Merge tiles
        final mergedValue = nonZero[i] * 2;
        result.add(mergedValue);
        score += mergedValue;
        i += 2;
      } else {
        result.add(nonZero[i]);
        i++;
      }
    }

    // Fill with zeros
    while (result.length < 4) {
      result.add(0);
    }

    return result;
  }

  bool _listsEqual(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  bool canMove() {
    // Check for empty cells
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (board[i][j] == 0) return true;
      }
    }

    // Check for possible merges
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        final current = board[i][j];
        if ((j < 3 && board[i][j + 1] == current) ||
            (i < 3 && board[i + 1][j] == current)) {
          return true;
        }
      }
    }

    return false;
  }

  bool hasWon() {
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (board[i][j] >= 2048) return true;
      }
    }
    return false;
  }
}

// Animated Background specifically for 2048 game
class AnimatedBackground2048 extends StatefulWidget {
  final Widget child;

  const AnimatedBackground2048({super.key, required this.child});

  @override
  State<AnimatedBackground2048> createState() => _AnimatedBackground2048State();
}

class _AnimatedBackground2048State extends State<AnimatedBackground2048>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base gradient background
        Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 2.0,
              colors: [
                Color(0xFF1E2A47),
                Color(0xFF0A0E1A),
              ],
            ),
          ),
        ),
        
        // Animated number tiles in background
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: NumberTilesPainter(animation: _controller.value),
              size: MediaQuery.of(context).size,
            );
          },
        ),
        
        // Content overlay
        widget.child,
      ],
    );
  }
}

class NumberTilesPainter extends CustomPainter {
  final double animation;
  final List<int> numbers = [2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048];

  NumberTilesPainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    final random = math.Random(42); // Fixed seed for consistent pattern
    
    for (int i = 0; i < 20; i++) {
      final x = (random.nextDouble() * size.width) + 
                (math.sin(animation * 2 * math.pi + i) * 100);
      final y = (random.nextDouble() * size.height) + 
                (math.cos(animation * 2 * math.pi + i) * 80);
      
      final opacity = (math.sin(animation * 2 * math.pi + i) * 0.1 + 0.05).clamp(0.02, 0.08);
      final number = numbers[i % numbers.length];
      
      // Draw tile background
      paint.color = Color.fromRGBO(74, 144, 226, opacity);
      final rect = Rect.fromLTWH(x - 30, y - 20, 60, 40);
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));
      canvas.drawRRect(rrect, paint);
      
      // Draw number (very faint)
      final textSpan = TextSpan(
        text: number.toString(),
        style: TextStyle(
          color: Colors.white.withOpacity(opacity * 2),
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      );
      
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant NumberTilesPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}