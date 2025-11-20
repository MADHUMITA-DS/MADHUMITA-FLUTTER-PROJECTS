import 'package:flutter/material.dart';
import 'dart:math' as math;

class ConnectFourPage extends StatefulWidget {
  const ConnectFourPage({super.key});

  @override
  State<ConnectFourPage> createState() => _ConnectFourPageState();
}

class _ConnectFourPageState extends State<ConnectFourPage> 
    with TickerProviderStateMixin {
  static const int rows = 6;
  static const int cols = 7;
  static const int empty = 0;
  static const int player = 1;
  static const int ai = 2;

  List<List<int>> board = List.generate(rows, (index) => List.filled(cols, empty));
  bool isPlayerTurn = true;
  bool gameOver = false;
  String gameStatus = "Your turn! Drop a red piece";
  int? winningPlayer;
  List<List<int>> winningCells = [];
  bool isThinking = false;

  late AnimationController _dropController;
  late AnimationController _winController;
  late Animation<double> _dropAnimation;
  late Animation<double> _winAnimation;

  int? droppingColumn;
  int? droppingRow;

  @override
  void initState() {
    super.initState();
    _dropController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _winController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _dropAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _dropController, curve: Curves.bounceOut),
    );
    
    _winAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _winController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _dropController.dispose();
    _winController.dispose();
    super.dispose();
  }

  void resetGame() {
    setState(() {
      board = List.generate(rows, (index) => List.filled(cols, empty));
      isPlayerTurn = true;
      gameOver = false;
      gameStatus = "Your turn! Drop a red piece";
      winningPlayer = null;
      winningCells = [];
      isThinking = false;
      droppingColumn = null;
      droppingRow = null;
    });
    _dropController.reset();
    _winController.reset();
  }

  int getLowestEmptyRow(int col) {
    for (int row = rows - 1; row >= 0; row--) {
      if (board[row][col] == empty) {
        return row;
      }
    }
    return -1; // Column is full
  }

  bool isValidMove(int col) {
    return col >= 0 && col < cols && board[0][col] == empty;
  }

  Future<void> dropPiece(int col, int player) async {
    if (!isValidMove(col) || gameOver) return;

    int row = getLowestEmptyRow(col);
    if (row == -1) return;

    setState(() {
      droppingColumn = col;
      droppingRow = row;
    });

    await _dropController.forward();

    setState(() {
      board[row][col] = player;
      droppingColumn = null;
      droppingRow = null;
    });

    _dropController.reset();

    if (checkWin(player)) {
      setState(() {
        gameOver = true;
        winningPlayer = player;
        gameStatus = player == _ConnectFourPageState.player 
          ? "🎉 You won! Congratulations!" 
          : "🤖 AI wins! Better luck next time!";
      });
      _winController.forward();
    } else if (isBoardFull()) {
      setState(() {
        gameOver = true;
        gameStatus = "🤝 It's a draw! Great game!";
      });
    } else {
      setState(() {
        isPlayerTurn = !isPlayerTurn;
        gameStatus = isPlayerTurn 
          ? "Your turn! Drop a red piece" 
          : "AI is thinking...";
      });

      if (!isPlayerTurn) {
        await Future.delayed(const Duration(milliseconds: 500));
        makeAIMove();
      }
    }
  }

  bool checkWin(int player) {
    winningCells = [];
    
    // Check all possible winning combinations
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        if (board[row][col] == player) {
          // Check horizontal
          if (col <= cols - 4) {
            bool win = true;
            List<List<int>> cells = [];
            for (int i = 0; i < 4; i++) {
              if (board[row][col + i] != player) {
                win = false;
                break;
              }
              cells.add([row, col + i]);
            }
            if (win) {
              winningCells = cells;
              return true;
            }
          }
          
          // Check vertical
          if (row <= rows - 4) {
            bool win = true;
            List<List<int>> cells = [];
            for (int i = 0; i < 4; i++) {
              if (board[row + i][col] != player) {
                win = false;
                break;
              }
              cells.add([row + i, col]);
            }
            if (win) {
              winningCells = cells;
              return true;
            }
          }
          
          // Check diagonal (top-left to bottom-right)
          if (row <= rows - 4 && col <= cols - 4) {
            bool win = true;
            List<List<int>> cells = [];
            for (int i = 0; i < 4; i++) {
              if (board[row + i][col + i] != player) {
                win = false;
                break;
              }
              cells.add([row + i, col + i]);
            }
            if (win) {
              winningCells = cells;
              return true;
            }
          }
          
          // Check diagonal (bottom-left to top-right)
          if (row >= 3 && col <= cols - 4) {
            bool win = true;
            List<List<int>> cells = [];
            for (int i = 0; i < 4; i++) {
              if (board[row - i][col + i] != player) {
                win = false;
                break;
              }
              cells.add([row - i, col + i]);
            }
            if (win) {
              winningCells = cells;
              return true;
            }
          }
        }
      }
    }
    return false;
  }

  bool isBoardFull() {
    for (int col = 0; col < cols; col++) {
      if (board[0][col] == empty) return false;
    }
    return true;
  }

  // AI Implementation using Minimax with Alpha-Beta Pruning
  void makeAIMove() async {
    setState(() {
      isThinking = true;
    });

    await Future.delayed(const Duration(milliseconds: 800));

    int bestCol = getBestMove();
    
    setState(() {
      isThinking = false;
    });

    await dropPiece(bestCol, ai);
  }

  int getBestMove() {
    int bestScore = -1000;
    int bestCol = 0;

    for (int col = 0; col < cols; col++) {
      if (isValidMove(col)) {
        int row = getLowestEmptyRow(col);
        board[row][col] = ai;
        
        int score = minimax(board, 6, -1000, 1000, false);
        
        board[row][col] = empty;
        
        if (score > bestScore) {
          bestScore = score;
          bestCol = col;
        }
      }
    }
    
    return bestCol;
  }

  int minimax(List<List<int>> board, int depth, int alpha, int beta, bool isMaximizing) {
    // Check terminal states
    if (checkWinForBoard(board, ai)) return 100;
    if (checkWinForBoard(board, player)) return -100;
    if (isBoardFullForBoard(board) || depth == 0) return evaluateBoard(board);

    if (isMaximizing) {
      int maxEval = -1000;
      for (int col = 0; col < cols; col++) {
        if (isValidMoveForBoard(board, col)) {
          int row = getLowestEmptyRowForBoard(board, col);
          board[row][col] = ai;
          
          int eval = minimax(board, depth - 1, alpha, beta, false);
          
          board[row][col] = empty;
          maxEval = math.max(maxEval, eval);
          alpha = math.max(alpha, eval);
          
          if (beta <= alpha) break; // Alpha-beta pruning
        }
      }
      return maxEval;
    } else {
      int minEval = 1000;
      for (int col = 0; col < cols; col++) {
        if (isValidMoveForBoard(board, col)) {
          int row = getLowestEmptyRowForBoard(board, col);
          board[row][col] = player;
          
          int eval = minimax(board, depth - 1, alpha, beta, true);
          
          board[row][col] = empty;
          minEval = math.min(minEval, eval);
          beta = math.min(beta, eval);
          
          if (beta <= alpha) break; // Alpha-beta pruning
        }
      }
      return minEval;
    }
  }

  int evaluateBoard(List<List<int>> board) {
    int score = 0;
    
    // Score center column
    for (int row = 0; row < rows; row++) {
      if (board[row][3] == ai) score += 3;
      if (board[row][3] == player) score -= 3;
    }
    
    // Score all possible 4-in-a-row positions
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        // Horizontal
        if (col <= cols - 4) {
          score += evaluateWindow([board[row][col], board[row][col+1], 
                                  board[row][col+2], board[row][col+3]]);
        }
        // Vertical
        if (row <= rows - 4) {
          score += evaluateWindow([board[row][col], board[row+1][col], 
                                  board[row+2][col], board[row+3][col]]);
        }
        // Diagonal
        if (row <= rows - 4 && col <= cols - 4) {
          score += evaluateWindow([board[row][col], board[row+1][col+1], 
                                  board[row+2][col+2], board[row+3][col+3]]);
        }
        if (row >= 3 && col <= cols - 4) {
          score += evaluateWindow([board[row][col], board[row-1][col+1], 
                                  board[row-2][col+2], board[row-3][col+3]]);
        }
      }
    }
    
    return score;
  }

  int evaluateWindow(List<int> window) {
    int score = 0;
    int aiCount = window.where((cell) => cell == ai).length;
    int playerCount = window.where((cell) => cell == player).length;
    int emptyCount = window.where((cell) => cell == empty).length;

    if (aiCount == 4) score += 100;
    else if (aiCount == 3 && emptyCount == 1) score += 10;
    else if (aiCount == 2 && emptyCount == 2) score += 2;

    if (playerCount == 4) score -= 100;
    else if (playerCount == 3 && emptyCount == 1) score -= 80;
    else if (playerCount == 2 && emptyCount == 2) score -= 2;

    return score;
  }

  // Helper methods for minimax
  bool checkWinForBoard(List<List<int>> board, int player) {
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        if (board[row][col] == player) {
          if ((col <= cols - 4 && 
               board[row][col] == player && board[row][col+1] == player && 
               board[row][col+2] == player && board[row][col+3] == player) ||
              (row <= rows - 4 && 
               board[row][col] == player && board[row+1][col] == player && 
               board[row+2][col] == player && board[row+3][col] == player) ||
              (row <= rows - 4 && col <= cols - 4 && 
               board[row][col] == player && board[row+1][col+1] == player && 
               board[row+2][col+2] == player && board[row+3][col+3] == player) ||
              (row >= 3 && col <= cols - 4 && 
               board[row][col] == player && board[row-1][col+1] == player && 
               board[row-2][col+2] == player && board[row-3][col+3] == player)) {
            return true;
          }
        }
      }
    }
    return false;
  }

  bool isBoardFullForBoard(List<List<int>> board) {
    for (int col = 0; col < cols; col++) {
      if (board[0][col] == empty) return false;
    }
    return true;
  }

  bool isValidMoveForBoard(List<List<int>> board, int col) {
    return col >= 0 && col < cols && board[0][col] == empty;
  }

  int getLowestEmptyRowForBoard(List<List<int>> board, int col) {
    for (int row = rows - 1; row >= 0; row--) {
      if (board[row][col] == empty) {
        return row;
      }
    }
    return -1;
  }

  bool isWinningCell(int row, int col) {
    return winningCells.any((cell) => cell[0] == row && cell[1] == col);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect Four'),
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: resetGame,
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
        child: SafeArea(
          child: Column(
            children: [
              // Game Status
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4A90E2).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.gamepad,
                        color: Color(0xFF4A90E2),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        gameStatus,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isThinking)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF50C878)),
                        ),
                      ),
                  ],
                ),
              ),

              // Game Board
              Expanded(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E3A8A),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF3B82F6),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1E3A8A).withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: AspectRatio(
                      aspectRatio: cols / rows,
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: rows * cols,
                        itemBuilder: (context, index) {
                          int row = index ~/ cols;
                          int col = index % cols;
                          int cellValue = board[row][col];
                          bool isWinning = isWinningCell(row, col);
                          bool isDropping = droppingColumn == col && droppingRow == row;

                          return GestureDetector(
                            onTap: () {
                              if (isPlayerTurn && !gameOver && !isThinking) {
                                dropPiece(col, player);
                              }
                            },
                            child: AnimatedBuilder(
                              animation: _winAnimation,
                              builder: (context, child) {
                                return Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E3A8A),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isWinning 
                                        ? Color.lerp(const Color(0xFF3B82F6), Colors.yellow, _winAnimation.value)!
                                        : const Color(0xFF3B82F6),
                                      width: isWinning ? 3 : 1,
                                    ),
                                    boxShadow: isWinning ? [
                                      BoxShadow(
                                        color: Colors.yellow.withOpacity(_winAnimation.value * 0.5),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                      ),
                                    ] : null,
                                  ),
                                  child: Center(
                                    child: AnimatedBuilder(
                                      animation: _dropAnimation,
                                      builder: (context, child) {
                                        if (cellValue == empty && !isDropping) {
                                          return Container();
                                        }

                                        double scale = 1.0;
                                        if (isDropping) {
                                          scale = _dropAnimation.value;
                                        } else if (isWinning) {
                                          scale = 1.0 + (_winAnimation.value * 0.2);
                                        }

                                        return Transform.scale(
                                          scale: scale,
                                          child: Container(
                                            width: double.infinity,
                                            height: double.infinity,
                                            margin: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: cellValue == player 
                                                ? const Color(0xFFDC2626) 
                                                : cellValue == ai
                                                  ? const Color(0xFFFCD34D)
                                                  : Colors.transparent,
                                              shape: BoxShape.circle,
                                              boxShadow: cellValue != empty ? [
                                                BoxShadow(
                                                  color: (cellValue == player 
                                                    ? const Color(0xFFDC2626) 
                                                    : const Color(0xFFFCD34D)).withOpacity(0.5),
                                                  blurRadius: 8,
                                                  spreadRadius: 1,
                                                ),
                                              ] : null,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

              // Controls
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    // Player indicator
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isPlayerTurn && !gameOver 
                            ? const Color(0xFFDC2626).withOpacity(0.2)
                            : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isPlayerTurn && !gameOver
                              ? const Color(0xFFDC2626)
                              : Colors.white.withOpacity(0.1),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: Color(0xFFDC2626),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'You',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 16),

                    // Reset button
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4A90E2).withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: resetGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A90E2),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'New Game',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 16),

                    // AI indicator
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: !isPlayerTurn && !gameOver 
                            ? const Color(0xFFFCD34D).withOpacity(0.2)
                            : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: !isPlayerTurn && !gameOver
                              ? const Color(0xFFFCD34D)
                              : Colors.white.withOpacity(0.1),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFCD34D),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'AI',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}