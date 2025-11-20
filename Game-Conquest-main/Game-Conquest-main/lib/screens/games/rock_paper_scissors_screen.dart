import 'package:flutter/material.dart';
import 'dart:math' as math;

// Fixed class name to match route expectations
class RockPaperScissorsScreen extends StatefulWidget {
  const RockPaperScissorsScreen({super.key});

  @override
  State<RockPaperScissorsScreen> createState() => _RockPaperScissorsScreenState();
}

class _RockPaperScissorsScreenState extends State<RockPaperScissorsScreen>
    with TickerProviderStateMixin {
  // Game state
  String playerChoice = '';
  String aiChoice = '';
  String gameResult = '';
  int playerScore = 0;
  int aiScore = 0;
  int roundsPlayed = 0;
  List<String> playerHistory = [];
  bool isPlaying = false;
  bool showResult = false;

  // Animation controllers
  late AnimationController _choiceAnimationController;
  late AnimationController _resultAnimationController;
  late AnimationController _pulseAnimationController;
  
  // Animations
  late Animation<double> _choiceAnimation;
  late Animation<double> _resultAnimation;
  late Animation<double> _pulseAnimation;

  // AI pattern recognition
  Map<String, int> playerPatterns = {
    'rock': 0,
    'paper': 0,
    'scissors': 0,
  };

  final List<String> choices = ['rock', 'paper', 'scissors'];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _choiceAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _resultAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _pulseAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _choiceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _choiceAnimationController,
      curve: Curves.elasticOut,
    ));

    _resultAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _resultAnimationController,
      curve: Curves.bounceOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseAnimationController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _choiceAnimationController.dispose();
    _resultAnimationController.dispose();
    _pulseAnimationController.dispose();
    super.dispose();
  }

  String _getAIChoice() {
    // Simple pattern recognition AI
    if (playerHistory.length < 3) {
      // Random choice for first few rounds
      return choices[_random.nextInt(3)];
    }

    // Analyze player patterns
    String mostFrequent = 'rock';
    int maxCount = playerPatterns['rock']!;
    
    playerPatterns.forEach((choice, count) {
      if (count > maxCount) {
        maxCount = count;
        mostFrequent = choice;
      }
    });

    // Counter the most frequent choice with some randomness
    if (_random.nextDouble() < 0.7) {
      // 70% chance to counter the pattern
      switch (mostFrequent) {
        case 'rock':
          return 'paper';
        case 'paper':
          return 'scissors';
        case 'scissors':
          return 'rock';
      }
    }

    // 30% chance for random choice to be unpredictable
    return choices[_random.nextInt(3)];
  }

  String _determineWinner(String player, String ai) {
    if (player == ai) return 'tie';
    
    if ((player == 'rock' && ai == 'scissors') ||
        (player == 'paper' && ai == 'rock') ||
        (player == 'scissors' && ai == 'paper')) {
      return 'player';
    }
    return 'ai';
  }

  void _playGame(String choice) {
    if (isPlaying) return;

    setState(() {
      isPlaying = true;
      playerChoice = choice;
      showResult = false;
    });

    // Update player patterns for AI learning
    playerPatterns[choice] = playerPatterns[choice]! + 1;
    playerHistory.add(choice);

    // Start choice animation
    _choiceAnimationController.forward();

    // Simulate thinking delay
    Future.delayed(const Duration(milliseconds: 1000), () {
      setState(() {
        aiChoice = _getAIChoice();
        gameResult = _determineWinner(playerChoice, aiChoice);
        roundsPlayed++;

        // Update scores
        if (gameResult == 'player') {
          playerScore++;
        } else if (gameResult == 'ai') {
          aiScore++;
        }

        showResult = true;
        isPlaying = false;
      });

      // Start result animation
      _resultAnimationController.forward();

      // Reset animations after showing result
      Future.delayed(const Duration(seconds: 2), () {
        _choiceAnimationController.reset();
        _resultAnimationController.reset();
      });
    });
  }

  void _resetGame() {
    setState(() {
      playerChoice = '';
      aiChoice = '';
      gameResult = '';
      playerScore = 0;
      aiScore = 0;
      roundsPlayed = 0;
      playerHistory.clear();
      playerPatterns = {'rock': 0, 'paper': 0, 'scissors': 0};
      showResult = false;
      isPlaying = false;
    });
    _choiceAnimationController.reset();
    _resultAnimationController.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rock Paper Scissors'),
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _resetGame,
          ),
        ],
      ),
      body: Container(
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 30),
              _buildScoreBoard(),
              const SizedBox(height: 40),
              _buildGameArea(),
              const SizedBox(height: 40),
              _buildChoiceButtons(),
              const SizedBox(height: 30),
              _buildGameStats(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF50C878).withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.back_hand,
                color: Color(0xFF50C878),
                size: 24,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Rock Paper Scissors',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF4A90E2),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'AI uses pattern recognition to predict your moves',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF8A9BB8),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildScoreBoard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                const Text(
                  'YOU',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF50C878),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$playerScore',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF50C878),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 2,
            height: 60,
            color: Colors.white.withOpacity(0.2),
          ),
          Expanded(
            child: Column(
              children: [
                const Text(
                  'AI',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE74C3C),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$aiScore',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE74C3C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameArea() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Player Choice
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Your Choice',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF8A9BB8),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedBuilder(
                  animation: _choiceAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1.0 + (_choiceAnimation.value * 0.2),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: playerChoice.isNotEmpty
                              ? const Color(0xFF50C878).withOpacity(0.2)
                              : Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: playerChoice.isNotEmpty
                                ? const Color(0xFF50C878)
                                : Colors.white.withOpacity(0.2),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _getChoiceEmoji(playerChoice),
                            style: const TextStyle(fontSize: 40),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          
          // VS Indicator
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (showResult)
                AnimatedBuilder(
                  animation: _resultAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _resultAnimation.value,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _getResultColor().withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _getResultColor(),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          _getResultText(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _getResultColor(),
                          ),
                        ),
                      ),
                    );
                  },
                )
              else
                const Text(
                  'VS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF8A9BB8),
                  ),
                ),
            ],
          ),
          
          // AI Choice
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'AI Choice',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF8A9BB8),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedBuilder(
                  animation: _choiceAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1.0 + (_choiceAnimation.value * 0.2),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: aiChoice.isNotEmpty
                              ? const Color(0xFFE74C3C).withOpacity(0.2)
                              : Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: aiChoice.isNotEmpty
                                ? const Color(0xFFE74C3C)
                                : Colors.white.withOpacity(0.2),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: isPlaying && aiChoice.isEmpty
                              ? const SizedBox(
                                  width: 30,
                                  height: 30,
                                  child: CircularProgressIndicator(
                                    color: Color(0xFFE74C3C),
                                    strokeWidth: 3,
                                  ),
                                )
                              : Text(
                                  _getChoiceEmoji(aiChoice),
                                  style: const TextStyle(fontSize: 40),
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceButtons() {
    return Column(
      children: [
        const Text(
          'Make Your Choice',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildChoiceButton('rock', '🪨', 'Rock'),
            _buildChoiceButton('paper', '📄', 'Paper'),
            _buildChoiceButton('scissors', '✂️', 'Scissors'),
          ],
        ),
      ],
    );
  }

  Widget _buildChoiceButton(String choice, String emoji, String label) {
    final isDisabled = isPlaying;
    
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: isDisabled ? 1.0 : _pulseAnimation.value,
          child: GestureDetector(
            onTap: isDisabled ? null : () => _playGame(choice),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDisabled
                      ? [
                          Colors.grey.withOpacity(0.3),
                          Colors.grey.withOpacity(0.1),
                        ]
                      : [
                          const Color(0xFF4A90E2).withOpacity(0.3),
                          const Color(0xFF4A90E2).withOpacity(0.1),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDisabled
                      ? Colors.grey.withOpacity(0.3)
                      : const Color(0xFF4A90E2).withOpacity(0.5),
                  width: 2,
                ),
                boxShadow: isDisabled
                    ? null
                    : [
                        BoxShadow(
                          color: const Color(0xFF4A90E2).withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDisabled
                          ? Colors.grey
                          : const Color(0xFF4A90E2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGameStats() {
    final winRate = roundsPlayed > 0 ? (playerScore / roundsPlayed * 100) : 0.0;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          const Text(
            'Game Statistics',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Rounds', '$roundsPlayed', Icons.games),
              _buildStatItem('Win Rate', '${winRate.toStringAsFixed(1)}%', Icons.trending_up),
              _buildStatItem('AI Learning', '${playerHistory.length} moves', Icons.smart_toy),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: const Color(0xFF4A90E2),
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF4A90E2),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF8A9BB8),
          ),
        ),
      ],
    );
  }

  String _getChoiceEmoji(String choice) {
    switch (choice) {
      case 'rock':
        return '🪨';
      case 'paper':
        return '📄';
      case 'scissors':
        return '✂️';
      default:
        return '❓';
    }
  }

  String _getResultText() {
    switch (gameResult) {
      case 'player':
        return 'You Win!';
      case 'ai':
        return 'AI Wins!';
      case 'tie':
        return 'Tie!';
      default:
        return '';
    }
  }

  Color _getResultColor() {
    switch (gameResult) {
      case 'player':
        return const Color(0xFF50C878);
      case 'ai':
        return const Color(0xFFE74C3C);
      case 'tie':
        return const Color(0xFFF39C12);
      default:
        return Colors.white;
    }
  }
}