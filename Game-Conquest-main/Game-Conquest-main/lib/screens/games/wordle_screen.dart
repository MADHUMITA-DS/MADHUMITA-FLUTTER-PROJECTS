import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';

class WordleScreen extends StatefulWidget {
  const WordleScreen({super.key});

  @override
  State<WordleScreen> createState() => _WordleScreenState();
}

class _WordleScreenState extends State<WordleScreen> {
  // Game state
  static const int maxAttempts = 6;
  static const int wordLength = 5;
  
  List<List<String>> board = List.generate(maxAttempts, (_) => List.filled(wordLength, ''));
  List<List<TileState>> tileStates = List.generate(maxAttempts, (_) => List.filled(wordLength, TileState.empty));
  Map<String, LetterState> keyboardState = {};
  
  int currentRow = 0;
  int currentCol = 0;
  String targetWord = '';
  GameStatus gameStatus = GameStatus.playing;
  
  // AI state
  List<String> aiGuesses = [];
  int aiCurrentRow = 0;
  bool isAiTurn = false;
  Timer? aiTimer;
  
  // Word list (subset for demo - in production, load from assets)
  final List<String> wordList = [
    'ABOUT', 'ABOVE', 'ABUSE', 'ACTOR', 'ACUTE', 'ADMIT', 'ADOPT', 'ADULT', 'AFTER', 'AGAIN',
    'AGENT', 'AGREE', 'AHEAD', 'ALARM', 'ALBUM', 'ALERT', 'ALIEN', 'ALIGN', 'ALIKE', 'ALIVE',
    'ALLOW', 'ALONE', 'ALONG', 'ALTER', 'ANGEL', 'ANGER', 'ANGLE', 'ANGRY', 'APART', 'APPLE',
    'APPLY', 'ARENA', 'ARGUE', 'ARISE', 'ARMED', 'ARMOR', 'ARRAY', 'ASIDE', 'ASSET', 'AVOID',
    'AWARD', 'AWARE', 'BADLY', 'BAKER', 'BASES', 'BASIC', 'BEACH', 'BEGAN', 'BEGIN', 'BEING',
    'BELOW', 'BENCH', 'BILLY', 'BIRTH', 'BLACK', 'BLAME', 'BLANK', 'BLAST', 'BLIND', 'BLOCK',
    'BLOOD', 'BOARD', 'BOOST', 'BOOTH', 'BOUND', 'BRAIN', 'BRAND', 'BRASS', 'BRAVE', 'BREAD',
    'BREAK', 'BREED', 'BRICK', 'BRIDE', 'BRIEF', 'BRING', 'BROAD', 'BROKE', 'BROWN', 'BUILD',
    'BUILT', 'BURST', 'BUYER', 'CABLE', 'CALIF', 'CARRY', 'CATCH', 'CAUSE', 'CHAIN', 'CHAIR',
    'CHAOS', 'CHARM', 'CHART', 'CHASE', 'CHEAP', 'CHECK', 'CHEST', 'CHIEF', 'CHILD', 'CHINA'
  ];

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  @override
  void dispose() {
    aiTimer?.cancel();
    super.dispose();
  }

  void _startNewGame() {
    setState(() {
      board = List.generate(maxAttempts, (_) => List.filled(wordLength, ''));
      tileStates = List.generate(maxAttempts, (_) => List.filled(wordLength, TileState.empty));
      keyboardState.clear();
      currentRow = 0;
      currentCol = 0;
      aiCurrentRow = 0;
      gameStatus = GameStatus.playing;
      targetWord = wordList[math.Random().nextInt(wordList.length)];
      aiGuesses.clear();
      isAiTurn = false;
    });
    
    // Start AI after a delay
    Timer(const Duration(seconds: 2), () {
      _startAiTurn();
    });
  }

  void _startAiTurn() {
    if (gameStatus != GameStatus.playing) return;
    
    setState(() {
      isAiTurn = true;
    });
    
    aiTimer = Timer.periodic(const Duration(milliseconds: 2000), (timer) {
      if (aiCurrentRow >= maxAttempts || gameStatus != GameStatus.playing) {
        timer.cancel();
        setState(() {
          isAiTurn = false;
        });
        return;
      }
      
      _makeAiGuess();
    });
  }

  void _makeAiGuess() {
    String aiGuess = _generateAiGuess();
    
    // Simulate AI typing
    for (int i = 0; i < wordLength; i++) {
      Timer(Duration(milliseconds: i * 200), () {
        if (mounted) {
          setState(() {
            board[aiCurrentRow][i] = aiGuess[i];
          });
        }
      });
    }
    
    // Evaluate AI guess
    Timer(Duration(milliseconds: wordLength * 200 + 500), () {
      if (mounted) {
        _evaluateAiGuess(aiGuess);
      }
    });
  }

  String _generateAiGuess() {
    // Simple AI strategy: random valid words, but smarter choices based on previous feedback
    if (aiGuesses.isEmpty) {
      // Start with a common word with diverse letters
      return 'AROSE';
    }
    
    // Filter words based on previous guesses
    List<String> possibleWords = wordList.where((word) {
      return _isValidAiGuess(word);
    }).toList();
    
    if (possibleWords.isEmpty) {
      return wordList[math.Random().nextInt(wordList.length)];
    }
    
    return possibleWords[math.Random().nextInt(possibleWords.length)];
  }

  bool _isValidAiGuess(String word) {
    // Check if word is consistent with previous feedback
    for (int guessIndex = 0; guessIndex < aiGuesses.length; guessIndex++) {
      String previousGuess = aiGuesses[guessIndex];
      List<TileState> previousStates = _evaluateGuess(previousGuess, targetWord);
      
      for (int i = 0; i < wordLength; i++) {
        String letter = previousGuess[i];
        TileState state = previousStates[i];
        
        if (state == TileState.correct && word[i] != letter) {
          return false;
        }
        if (state == TileState.wrongPosition && (word[i] == letter || !word.contains(letter))) {
          return false;
        }
        if (state == TileState.wrong && word.contains(letter)) {
          return false;
        }
      }
    }
    return true;
  }

  void _evaluateAiGuess(String guess) {
    aiGuesses.add(guess);
    List<TileState> states = _evaluateGuess(guess, targetWord);
    
    setState(() {
      for (int i = 0; i < wordLength; i++) {
        tileStates[aiCurrentRow][i] = states[i];
      }
      
      if (guess == targetWord) {
        gameStatus = GameStatus.aiWon;
        aiTimer?.cancel();
        isAiTurn = false;
      } else if (aiCurrentRow >= maxAttempts - 1) {
        gameStatus = gameStatus == GameStatus.playing ? GameStatus.lost : gameStatus;
        aiTimer?.cancel();
        isAiTurn = false;
      } else {
        aiCurrentRow++;
      }
    });
  }

  List<TileState> _evaluateGuess(String guess, String target) {
    List<TileState> states = List.filled(wordLength, TileState.wrong);
    List<String> targetLetters = target.split('');
    List<String> guessLetters = guess.split('');
    
    // Check correct positions first
    for (int i = 0; i < wordLength; i++) {
      if (guessLetters[i] == targetLetters[i]) {
        states[i] = TileState.correct;
        targetLetters[i] = '';
        guessLetters[i] = '';
      }
    }
    
    // Check wrong positions
    for (int i = 0; i < wordLength; i++) {
      if (guessLetters[i] != '' && targetLetters.contains(guessLetters[i])) {
        states[i] = TileState.wrongPosition;
        int index = targetLetters.indexOf(guessLetters[i]);
        targetLetters[index] = '';
      }
    }
    
    return states;
  }

  void _onKeyPressed(String key) {
    if (gameStatus != GameStatus.playing || isAiTurn) return;
    
    setState(() {
      if (key == 'ENTER') {
        if (currentCol == wordLength) {
          _submitGuess();
        }
      } else if (key == 'DELETE') {
        if (currentCol > 0) {
          currentCol--;
          board[currentRow][currentCol] = '';
        }
      } else if (currentCol < wordLength && key.length == 1) {
        board[currentRow][currentCol] = key;
        currentCol++;
      }
    });
  }

  void _submitGuess() {
    String guess = board[currentRow].join('');
    
    if (guess.length != wordLength) return;
    if (!wordList.contains(guess)) {
      _showMessage('Not a valid word!');
      return;
    }
    
    List<TileState> states = _evaluateGuess(guess, targetWord);
    
    setState(() {
      for (int i = 0; i < wordLength; i++) {
        tileStates[currentRow][i] = states[i];
        String letter = board[currentRow][i];
        
        if (states[i] == TileState.correct) {
          keyboardState[letter] = LetterState.correct;
        } else if (states[i] == TileState.wrongPosition && keyboardState[letter] != LetterState.correct) {
          keyboardState[letter] = LetterState.wrongPosition;
        } else if (states[i] == TileState.wrong && keyboardState[letter] == null) {
          keyboardState[letter] = LetterState.wrong;
        }
      }
      
      if (guess == targetWord) {
        gameStatus = GameStatus.won;
        aiTimer?.cancel();
        isAiTurn = false;
      } else if (currentRow >= maxAttempts - 1) {
        gameStatus = gameStatus == GameStatus.playing ? GameStatus.lost : gameStatus;
        aiTimer?.cancel();
        isAiTurn = false;
      } else {
        currentRow++;
        currentCol = 0;
      }
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF4A90E2),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wordle AI Challenge'),
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _startNewGame,
          ),
        ],
      ),
      body: AnimatedBackground(
        child: Column(
          children: [
            // Game Status Header
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatusCard(
                    'You',
                    '${currentRow}/6',
                    gameStatus == GameStatus.won ? const Color(0xFF50C878) : const Color(0xFF4A90E2),
                    !isAiTurn && gameStatus == GameStatus.playing,
                  ),
                  _buildStatusCard(
                    'AI',
                    '${aiCurrentRow}/6',
                    gameStatus == GameStatus.aiWon ? const Color(0xFFE74C3C) : const Color(0xFF9B59B6),
                    isAiTurn,
                  ),
                ],
              ),
            ),
            
            // Game Board
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Player Board (Left)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.person, color: Color(0xFF4A90E2), size: 20),
                              const SizedBox(width: 8),
                              const Text(
                                'Your Guesses',
                                style: TextStyle(
                                  color: Color(0xFF4A90E2),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildGameBoard(isAI: false),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // AI Board (Right)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.smart_toy, color: Color(0xFF9B59B6), size: 20),
                              const SizedBox(width: 8),
                              Text(
                                isAiTurn ? 'AI is thinking...' : 'AI Guesses',
                                style: const TextStyle(
                                  color: Color(0xFF9B59B6),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (isAiTurn) ...[
                                const SizedBox(width: 8),
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF9B59B6)),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildGameBoard(isAI: true),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Game Result
                    if (gameStatus != GameStatus.playing) _buildGameResult(),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            
            // Keyboard
            if (gameStatus == GameStatus.playing && !isAiTurn) _buildKeyboard(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(String title, String value, Color color, bool isActive) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isActive ? color.withOpacity(0.2) : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? color : Colors.white.withOpacity(0.1),
          width: isActive ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: isActive ? color : const Color(0xFF8A9BB8),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameBoard({required bool isAI}) {
    int maxRows = isAI ? aiCurrentRow + 1 : currentRow + 1;
    maxRows = maxRows.clamp(0, maxAttempts);
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: List.generate(maxRows, (row) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(wordLength, (col) {
                String letter = isAI 
                  ? (row < aiGuesses.length ? aiGuesses[row][col] : '')
                  : board[row][col];
                TileState state = isAI
                  ? (row < aiGuesses.length ? _evaluateGuess(aiGuesses[row], targetWord)[col] : TileState.empty)
                  : tileStates[row][col];
                
                return Padding(
                  padding: const EdgeInsets.all(2),
                  child: _buildTile(letter, state),
                );
              }),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTile(String letter, TileState state) {
    Color backgroundColor;
    Color borderColor;
    Color textColor = Colors.white;
    
    switch (state) {
      case TileState.correct:
        backgroundColor = const Color(0xFF50C878);
        borderColor = const Color(0xFF50C878);
        break;
      case TileState.wrongPosition:
        backgroundColor = const Color(0xFFF39C12);
        borderColor = const Color(0xFFF39C12);
        break;
      case TileState.wrong:
        backgroundColor = const Color(0xFF8A9BB8);
        borderColor = const Color(0xFF8A9BB8);
        break;
      case TileState.empty:
        backgroundColor = Colors.transparent;
        borderColor = Colors.white.withOpacity(0.3);
        textColor = const Color(0xFF8A9BB8);
        break;
    }
    
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildGameResult() {
    String resultText;
    Color resultColor;
    IconData resultIcon;
    
    switch (gameStatus) {
      case GameStatus.won:
        resultText = 'You Won! 🎉';
        resultColor = const Color(0xFF50C878);
        resultIcon = Icons.emoji_events;
        break;
      case GameStatus.aiWon:
        resultText = 'AI Won! 🤖';
        resultColor = const Color(0xFFE74C3C);
        resultIcon = Icons.smart_toy;
        break;
      case GameStatus.lost:
        resultText = 'Game Over!';
        resultColor = const Color(0xFF8A9BB8);
        resultIcon = Icons.refresh;
        break;
      default:
        return const SizedBox.shrink();
    }
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: resultColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: resultColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(resultIcon, color: resultColor, size: 40),
          const SizedBox(height: 12),
          Text(
            resultText,
            style: TextStyle(
              color: resultColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'The word was: $targetWord',
            style: const TextStyle(
              color: Color(0xFF8A9BB8),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _startNewGame,
            style: ElevatedButton.styleFrom(
              backgroundColor: resultColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyboard() {
    const List<List<String>> keyboardLayout = [
      ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
      ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
      ['ENTER', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', 'DELETE'],
    ];
    
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: keyboardLayout.map((row) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row.map((key) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _buildKey(key),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildKey(String key) {
    Color backgroundColor = Colors.white.withOpacity(0.1);
    Color textColor = Colors.white;
    
    if (keyboardState.containsKey(key)) {
      switch (keyboardState[key]!) {
        case LetterState.correct:
          backgroundColor = const Color(0xFF50C878);
          break;
        case LetterState.wrongPosition:
          backgroundColor = const Color(0xFFF39C12);
          break;
        case LetterState.wrong:
          backgroundColor = const Color(0xFF8A9BB8);
          break;
      }
    }
    
    double width = key.length > 1 ? 60 : 35;
    
    return Container(
      width: width,
      height: 45,
      child: ElevatedButton(
        onPressed: () => _onKeyPressed(key),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
          padding: EdgeInsets.zero,
          elevation: 0,
        ),
        child: Text(
          key == 'DELETE' ? '⌫' : key,
          style: TextStyle(
            fontSize: key.length > 1 ? 12 : 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

enum TileState { empty, wrong, wrongPosition, correct }
enum LetterState { wrong, wrongPosition, correct }
enum GameStatus { playing, won, lost, aiWon }

// You'll need to add this AnimatedBackground widget if it's not already in your main file
class AnimatedBackground extends StatefulWidget {
  final Widget child;

  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller1;
  late AnimationController _controller2;
  late AnimationController _controller3;

  @override
  void initState() {
    super.initState();
    _controller1 = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    
    _controller2 = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    )..repeat();
    
    _controller3 = AnimationController(
      duration: const Duration(seconds: 25),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    _controller3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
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
        widget.child,
      ],
    );
  }
}