import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../../widgets/animated_background.dart';

class SnakeGameScreen extends StatefulWidget {
  const SnakeGameScreen({super.key});

  @override
  State<SnakeGameScreen> createState() => _SnakeGameScreenState();
}

class _SnakeGameScreenState extends State<SnakeGameScreen>
    with TickerProviderStateMixin {
  // Game variables
  static const int boardSize = 20;
  List<Offset> snake = [const Offset(10, 10)];
  Offset food = const Offset(15, 15);
  Direction direction = Direction.right;
  Timer? gameTimer;
  int score = 0;
  bool isGameOver = false;
  bool isPlaying = false;

  // Animation controllers
  late AnimationController _scoreAnimationController;
  late AnimationController _gameOverAnimationController;
  late AnimationController _foodPulseController;
  late AnimationController _snakeHeadRotationController;
  late AnimationController _buttonScaleController;

  // Animations
  late Animation<double> _scoreScaleAnimation;
  late Animation<double> _gameOverScaleAnimation;
  late Animation<double> _foodPulseAnimation;
  late Animation<double> _snakeHeadRotationAnimation;
  late Animation<double> _buttonScaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _generateFood();
  }

  void _initializeAnimations() {
    // Score animation
    _scoreAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scoreScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _scoreAnimationController,
      curve: Curves.elasticOut,
    ));

    // Game over animation
    _gameOverAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _gameOverScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _gameOverAnimationController,
      curve: Curves.bounceOut,
    ));

    // Food pulse animation
    _foodPulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _foodPulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _foodPulseController,
      curve: Curves.easeInOut,
    ));

    // Snake head rotation animation
    _snakeHeadRotationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _snakeHeadRotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _snakeHeadRotationController,
      curve: Curves.easeInOut,
    ));

    // Button scale animation
    _buttonScaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _buttonScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _buttonScaleController,
      curve: Curves.easeInOut,
    ));

    // Start food pulsing animation
    _foodPulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    _scoreAnimationController.dispose();
    _gameOverAnimationController.dispose();
    _foodPulseController.dispose();
    _snakeHeadRotationController.dispose();
    _buttonScaleController.dispose();
    super.dispose();
  }

  void _startGame() {
    if (gameTimer != null) gameTimer!.cancel();

    setState(() {
      snake = [const Offset(10, 10)];
      direction = Direction.right;
      score = 0;
      isGameOver = false;
      isPlaying = true;
    });

    _generateFood();

    gameTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      _updateGame();
    });
  }

  void _updateGame() {
    if (isGameOver) return;

    setState(() {
      // Move snake
      Offset newHead = _getNewHead();

      // Check wall collision
      if (newHead.dx < 0 ||
          newHead.dx >= boardSize ||
          newHead.dy < 0 ||
          newHead.dy >= boardSize) {
        _gameOver();
        return;
      }

      // Check self collision
      if (snake.contains(newHead)) {
        _gameOver();
        return;
      }

      snake.insert(0, newHead);

      // Check food collision
      if (newHead == food) {
        score += 10;
        _animateScoreIncrease();
        _generateFood();
      } else {
        snake.removeLast();
      }
    });
  }

  void _animateScoreIncrease() {
    _scoreAnimationController.forward().then((_) {
      _scoreAnimationController.reverse();
    });
  }

  Offset _getNewHead() {
    Offset head = snake.first;
    switch (direction) {
      case Direction.up:
        return Offset(head.dx, head.dy - 1);
      case Direction.down:
        return Offset(head.dx, head.dy + 1);
      case Direction.left:
        return Offset(head.dx - 1, head.dy);
      case Direction.right:
        return Offset(head.dx + 1, head.dy);
    }
  }

  void _generateFood() {
    Random random = Random();
    Offset newFood;
    do {
      newFood = Offset(
        random.nextInt(boardSize).toDouble(),
        random.nextInt(boardSize).toDouble(),
      );
    } while (snake.contains(newFood));

    food = newFood;
  }

  void _gameOver() {
    gameTimer?.cancel();
    setState(() {
      isGameOver = true;
      isPlaying = false;
    });
    _gameOverAnimationController.forward();
  }

  void _changeDirection(Direction newDirection) {
    if (!isPlaying) return;

    // Prevent reverse direction
    if ((direction == Direction.up && newDirection == Direction.down) ||
        (direction == Direction.down && newDirection == Direction.up) ||
        (direction == Direction.left && newDirection == Direction.right) ||
        (direction == Direction.right && newDirection == Direction.left)) {
      return;
    }

    direction = newDirection;
    _snakeHeadRotationController.forward().then((_) {
      _snakeHeadRotationController.reset();
    });
  }

  double _getHeadRotation() {
    switch (direction) {
      case Direction.up:
        return -pi / 2;
      case Direction.down:
        return pi / 2;
      case Direction.left:
        return pi;
      case Direction.right:
        return 0;
    }
  }

  void _onButtonPressed() {
    _buttonScaleController.forward().then((_) {
      _buttonScaleController.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Snake vs AI'),
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: AnimatedBuilder(
                animation: _scoreScaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scoreScaleAnimation.value,
                    child: Text(
                      'Score: $score',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF50C878),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: AnimatedBackground(
        child: Column(
          children: [
            // Game Board
            Expanded(
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: boardSize,
                      ),
                      itemCount: boardSize * boardSize,
                      itemBuilder: (context, index) {
                        int x = index % boardSize;
                        int y = index ~/ boardSize;
                        Offset position = Offset(x.toDouble(), y.toDouble());

                        bool isSnakeBody = snake.contains(position);
                        bool isSnakeHead = snake.isNotEmpty && snake.first == position;
                        bool isFood = food == position;

                        if (isSnakeHead) {
                          return _buildSnakeHead();
                        } else if (isSnakeBody) {
                          return _buildSnakeBody(snake.indexOf(position));
                        } else if (isFood) {
                          return _buildFood();
                        } else {
                          return _buildEmptyCell();
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),

            // Controls
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  if (!isPlaying && !isGameOver)
                    AnimatedScale(
                      scale: _buttonScaleAnimation.value,
                      duration: const Duration(milliseconds: 150),
                      child: ElevatedButton(
                        onPressed: () {
                          _onButtonPressed();
                          _startGame();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF50C878),
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          elevation: 8,
                          shadowColor: const Color(0xFF50C878).withOpacity(0.3),
                        ),
                        child: const Text(
                          'Start Game',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                  if (isGameOver)
                    AnimatedBuilder(
                      animation: _gameOverScaleAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _gameOverScaleAnimation.value,
                          child: Column(
                            children: [
                              const Text(
                                'Game Over!',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFE74C3C),
                                  shadows: [
                                    Shadow(
                                      blurRadius: 10.0,
                                      color: Colors.red,
                                      offset: Offset(0, 0),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  _onButtonPressed();
                                  _gameOverAnimationController.reset();
                                  _startGame();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4A90E2),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 32, vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  elevation: 8,
                                  shadowColor: const Color(0xFF4A90E2).withOpacity(0.3),
                                ),
                                child: const Text(
                                  'Play Again',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                  if (isPlaying) _buildGameControls(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSnakeHead() {
    return AnimatedBuilder(
      animation: _snakeHeadRotationAnimation,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            gradient: const RadialGradient(
              colors: [Color(0xFF50C878), Color(0xFF228B22)],
            ),
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF50C878).withOpacity(0.5),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Transform.rotate(
            angle: _getHeadRotation(),
            child: const Icon(
              Icons.arrow_forward,
              color: Colors.white,
              size: 12,
            ),
          ),
        );
      },
    );
  }

  Widget _buildSnakeBody(int index) {
    double opacity = 1.0 - (index * 0.05).clamp(0.0, 0.5);
    return Container(
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: Color(0xFF4A90E2).withOpacity(opacity),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 0.5,
        ),
      ),
    );
  }

  Widget _buildFood() {
    return AnimatedBuilder(
      animation: _foodPulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _foodPulseAnimation.value,
          child: Container(
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              gradient: const RadialGradient(
                colors: [Color(0xFFFF6B6B), Color(0xFFE74C3C)],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE74C3C).withOpacity(0.6),
                  blurRadius: 6,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.circle,
              color: Colors.white,
              size: 8,
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyCell() {
    return Container(
      margin: const EdgeInsets.all(0.5),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }

  Widget _buildGameControls() {
    return Column(
      children: [
        // Up button
        AnimatedScale(
          scale: _buttonScaleAnimation.value,
          duration: const Duration(milliseconds: 150),
          child: _buildControlButton(
            icon: Icons.keyboard_arrow_up,
            onPressed: () => _changeDirection(Direction.up),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Left button
            AnimatedScale(
              scale: _buttonScaleAnimation.value,
              duration: const Duration(milliseconds: 150),
              child: _buildControlButton(
                icon: Icons.keyboard_arrow_left,
                onPressed: () => _changeDirection(Direction.left),
              ),
            ),
            // Right button
            AnimatedScale(
              scale: _buttonScaleAnimation.value,
              duration: const Duration(milliseconds: 150),
              child: _buildControlButton(
                icon: Icons.keyboard_arrow_right,
                onPressed: () => _changeDirection(Direction.right),
              ),
            ),
          ],
        ),
        // Down button
        AnimatedScale(
          scale: _buttonScaleAnimation.value,
          duration: const Duration(milliseconds: 150),
          child: _buildControlButton(
            icon: Icons.keyboard_arrow_down,
            onPressed: () => _changeDirection(Direction.down),
          ),
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.2),
            Colors.white.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: IconButton(
        onPressed: () {
          _onButtonPressed();
          onPressed();
        },
        icon: Icon(icon, size: 48),
        color: Colors.white,
        splashColor: Colors.white.withOpacity(0.3),
        highlightColor: Colors.transparent,
      ),
    );
  }
}

enum Direction { up, down, left, right }