import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';

class SudokuScreen extends StatefulWidget {
  const SudokuScreen({super.key});

  @override
  State<SudokuScreen> createState() => _SudokuScreenState();
}

class _SudokuScreenState extends State<SudokuScreen> with TickerProviderStateMixin {
  late SudokuGame _game;
  late AnimationController _solveAnimationController;
  late AnimationController _backgroundController;
  int? _selectedRow;
  int? _selectedCol;
  bool _isPlayerMode = true;
  bool _isSolving = false;
  Timer? _solveTimer;
  int _playerScore = 0;
  int _aiScore = 0;
  int _playerMoves = 0;
  int _aiMoves = 0;
  Stopwatch _playerStopwatch = Stopwatch();
  Stopwatch _aiStopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    _game = SudokuGame();
    _solveAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    _generateNewPuzzle();
  }

  @override
  void dispose() {
    _solveAnimationController.dispose();
    _backgroundController.dispose();
    _solveTimer?.cancel();
    super.dispose();
  }

  void _generateNewPuzzle() {
    setState(() {
      _game.generatePuzzle();
      _selectedRow = null;
      _selectedCol = null;
      _playerScore = 0;
      _aiScore = 0;
      _playerMoves = 0;
      _aiMoves = 0;
      _playerStopwatch.reset();
      _aiStopwatch.reset();
      _isSolving = false;
    });
    if (_isPlayerMode) {
      _playerStopwatch.start();
    }
  }

  void _onCellTap(int row, int col) {
    if (!_isPlayerMode || _isSolving) return;
    
    setState(() {
      if (_selectedRow == row && _selectedCol == col) {
        _selectedRow = null;
        _selectedCol = null;
      } else {
        _selectedRow = row;
        _selectedCol = col;
      }
    });
  }

  void _onNumberTap(int number) {
    if (_selectedRow == null || _selectedCol == null || !_isPlayerMode || _isSolving) return;
    
    if (_game.isValidMove(_selectedRow!, _selectedCol!, number)) {
      setState(() {
        _game.setCell(_selectedRow!, _selectedCol!, number);
        _playerMoves++;
        _playerScore += 10;
        _selectedRow = null;
        _selectedCol = null;
      });
      
      if (_game.isComplete()) {
        _playerStopwatch.stop();
        _showGameComplete(true);
      }
    } else {
      _showInvalidMoveMessage();
    }
  }

  void _startAISolve() {
    if (_isSolving) return;
    
    setState(() {
      _isSolving = true;
      _isPlayerMode = false;
      _aiStopwatch.start();
    });
    
    _solveWithAnimation();
  }

  void _solveWithAnimation() async {
    final moves = _game.getSolutionSteps();
    
    for (int i = 0; i < moves.length; i++) {
      if (!_isSolving) break;
      
      final move = moves[i];
      
      setState(() {
        _game.setCell(move.row, move.col, move.value);
        _aiMoves++;
        _aiScore += 15; // AI gets bonus points
        _selectedRow = move.row;
        _selectedCol = move.col;
      });
      
      _solveAnimationController.forward().then((_) {
        _solveAnimationController.reverse();
      });
      
      await Future.delayed(const Duration(milliseconds: 200));
    }
    
    setState(() {
      _isSolving = false;
      _selectedRow = null;
      _selectedCol = null;
    });
    
    _aiStopwatch.stop();
    
    if (_game.isComplete()) {
      _showGameComplete(false);
    }
  }

  void _showGameComplete(bool playerWon) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E2A47),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              playerWon ? Icons.emoji_events : Icons.smart_toy,
              color: playerWon ? const Color(0xFFF39C12) : const Color(0xFF4A90E2),
              size: 28,
            ),
            const SizedBox(width: 12),
            Text(
              playerWon ? 'You Won!' : 'AI Won!',
              style: TextStyle(
                color: playerWon ? const Color(0xFFF39C12) : const Color(0xFF4A90E2),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildScoreRow('Your Score', _playerScore, _playerMoves, _playerStopwatch.elapsed),
            const SizedBox(height: 16),
            _buildScoreRow('AI Score', _aiScore, _aiMoves, _aiStopwatch.elapsed),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _generateNewPuzzle();
            },
            child: const Text('New Game', style: TextStyle(color: Color(0xFF4A90E2))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A90E2),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreRow(String title, int score, int moves, Duration time) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('$score pts', style: const TextStyle(color: Color(0xFF50C878), fontWeight: FontWeight.bold)),
            Text('$moves moves', style: const TextStyle(color: Color(0xFF8A9BB8), fontSize: 12)),
            Text('${time.inMinutes}:${(time.inSeconds % 60).toString().padLeft(2, '0')}', 
                 style: const TextStyle(color: Color(0xFF8A9BB8), fontSize: 12)),
          ],
        ),
      ],
    );
  }

  void _showInvalidMoveMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Invalid move! Check row, column, and 3x3 box constraints.'),
        backgroundColor: Color(0xFFE74C3C),
        duration: Duration(seconds: 2),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sudoku Solver'),
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _generateNewPuzzle,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 2.0,
            colors: [Color(0xFF1E2A47), Color(0xFF0A0E1A)],
          ),
        ),
        child: AnimatedBuilder(
          animation: _backgroundController,
          builder: (context, child) {
            return CustomPaint(
              painter: SudokuBackgroundPainter(_backgroundController.value),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Game Stats
                    Row(
                      children: [
                        Expanded(child: _buildStatCard('Your Score', _playerScore, Icons.person, const Color(0xFF4A90E2))),
                        const SizedBox(width: 16),
                        Expanded(child: _buildStatCard('AI Score', _aiScore, Icons.smart_toy, const Color(0xFF50C878))),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Mode Toggle
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () => setState(() => _isPlayerMode = true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              decoration: BoxDecoration(
                                color: _isPlayerMode ? const Color(0xFF4A90E2) : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Your Turn',
                                style: TextStyle(
                                  color: _isPlayerMode ? Colors.white : const Color(0xFF8A9BB8),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _startAISolve,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              decoration: BoxDecoration(
                                color: !_isPlayerMode ? const Color(0xFF50C878) : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'AI Solve',
                                style: TextStyle(
                                  color: !_isPlayerMode ? Colors.white : const Color(0xFF8A9BB8),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Sudoku Grid
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: _buildSudokuGrid(),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Number Pad
                    if (_isPlayerMode && !_isSolving) _buildNumberPad(),
                    
                    const SizedBox(height: 20),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _generateNewPuzzle,
                            icon: const Icon(Icons.refresh),
                            label: const Text('New Puzzle'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE74C3C),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isSolving ? null : _startAISolve,
                            icon: _isSolving 
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.auto_fix_high),
                            label: Text(_isSolving ? 'Solving...' : 'AI Solve'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF50C878),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, int value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF8A9BB8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSudokuGrid() {
    return AspectRatio(
      aspectRatio: 1.0,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 9,
          childAspectRatio: 1.0,
          crossAxisSpacing: 1,
          mainAxisSpacing: 1,
        ),
        itemCount: 81,
        itemBuilder: (context, index) {
          final row = index ~/ 9;
          final col = index % 9;
          return _buildSudokuCell(row, col);
        },
      ),
    );
  }

  Widget _buildSudokuCell(int row, int col) {
    final value = _game.getCell(row, col);
    final isSelected = _selectedRow == row && _selectedCol == col;
    final isOriginal = _game.isOriginalCell(row, col);
    final isHighlighted = _selectedRow == row || _selectedCol == col || 
                         (_selectedRow != null && _selectedCol != null && 
                          _getBoxIndex(row, col) == _getBoxIndex(_selectedRow!, _selectedCol!));

    return GestureDetector(
      onTap: () => _onCellTap(row, col),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF4A90E2).withOpacity(0.3)
              : isHighlighted
                  ? Colors.white.withOpacity(0.1)
                  : Colors.white.withOpacity(0.05),
          border: Border.all(
            color: _getBorderColor(row, col),
            width: _getBorderWidth(row, col),
          ),
        ),
        child: AnimatedScale(
          scale: isSelected ? 1.1 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Center(
            child: value != 0
                ? Text(
                    '$value',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isOriginal
                          ? Colors.white
                          : const Color(0xFF4A90E2),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildNumberPad() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          const Text(
            'Select Number',
            style: TextStyle(
              color: Color(0xFF8A9BB8),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              childAspectRatio: 1.2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 10,
            itemBuilder: (context, index) {
              if (index == 9) {
                return GestureDetector(
                  onTap: () {
                    if (_selectedRow != null && _selectedCol != null) {
                      setState(() {
                        _game.setCell(_selectedRow!, _selectedCol!, 0);
                      });
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFE74C3C).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE74C3C).withOpacity(0.5)),
                    ),
                    child: const Icon(
                      Icons.clear,
                      color: Color(0xFFE74C3C),
                      size: 20,
                    ),
                  ),
                );
              }
              
              final number = index + 1;
              return GestureDetector(
                onTap: () => _onNumberTap(number),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF4A90E2).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF4A90E2).withOpacity(0.5)),
                  ),
                  child: Center(
                    child: Text(
                      '$number',
                      style: const TextStyle(
                        color: Color(0xFF4A90E2),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Color _getBorderColor(int row, int col) {
    if ((row == 2 || row == 5) && (col == 2 || col == 5)) {
      return const Color(0xFF4A90E2);
    } else if (row == 2 || row == 5 || col == 2 || col == 5) {
      return const Color(0xFF4A90E2);
    }
    return Colors.white.withOpacity(0.3);
  }

  double _getBorderWidth(int row, int col) {
    if ((row + 1) % 3 == 0 || (col + 1) % 3 == 0) {
      return 2.0;
    }
    return 0.5;
  }

  int _getBoxIndex(int row, int col) {
    return (row ~/ 3) * 3 + (col ~/ 3);
  }
}

class SudokuBackgroundPainter extends CustomPainter {
  final double animation;

  SudokuBackgroundPainter(this.animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Draw floating number patterns
    final random = math.Random(42);
    for (int i = 0; i < 20; i++) {
      final x = (random.nextDouble() * size.width) + 
                (math.sin(animation * 2 * math.pi + i) * 30);
      final y = (random.nextDouble() * size.height) + 
                (math.cos(animation * 2 * math.pi + i) * 20);
      
      final opacity = (math.sin(animation * 2 * math.pi + i) * 0.2 + 0.3).clamp(0.1, 0.5);
      paint.color = Color.fromRGBO(74, 144, 226, opacity);
      paint.style = PaintingStyle.fill;
      
      // Draw grid patterns
      final gridSize = 30.0;
      for (int row = 0; row < 3; row++) {
        for (int col = 0; col < 3; col++) {
          final cellX = x + col * (gridSize / 3);
          final cellY = y + row * (gridSize / 3);
          final rect = Rect.fromLTWH(cellX, cellY, gridSize / 3, gridSize / 3);
          canvas.drawRect(rect, paint);
        }
      }
    }

    // Draw connecting lines between grids
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 0.5;
    for (int i = 0; i < 5; i++) {
      final startX = size.width * 0.1 + (animation * size.width * 0.8);
      final startY = size.height * 0.2 + (i * size.height * 0.15);
      final endX = size.width * 0.9 - (animation * size.width * 0.8);
      final endY = startY + (math.sin(animation * 2 * math.pi + i) * 50);
      
      final opacity = (math.cos(animation * 2 * math.pi + i) * 0.3 + 0.3).clamp(0.1, 0.4);
      paint.color = Color.fromRGBO(80, 200, 120, opacity);
      
      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
    }
  }

  @override
  bool shouldRepaint(covariant SudokuBackgroundPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}

class SudokuGame {
  List<List<int>> _grid = List.generate(9, (_) => List.filled(9, 0));
  List<List<bool>> _original = List.generate(9, (_) => List.filled(9, false));
  
  void generatePuzzle() {
    // Clear the grid
    _grid = List.generate(9, (_) => List.filled(9, 0));
    _original = List.generate(9, (_) => List.filled(9, false));
    
    // Generate a complete valid Sudoku
    _generateComplete();
    
    // Remove numbers to create puzzle
    _removeCells();
  }
  
  void _generateComplete() {
    _solveSudoku(_grid);
  }
  
  void _removeCells() {
    final random = math.Random();
    final cellsToRemove = 40 + random.nextInt(15); // Remove 40-54 cells
    
    // Mark all cells as original first
    for (int i = 0; i < 9; i++) {
      for (int j = 0; j < 9; j++) {
        _original[i][j] = true;
      }
    }
    
    for (int i = 0; i < cellsToRemove; i++) {
      int row, col;
      do {
        row = random.nextInt(9);
        col = random.nextInt(9);
      } while (_grid[row][col] == 0);
      
      _grid[row][col] = 0;
      _original[row][col] = false;
    }
  }
  
  bool _solveSudoku(List<List<int>> grid) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (grid[row][col] == 0) {
          for (int num = 1; num <= 9; num++) {
            if (_isValidPlacement(grid, row, col, num)) {
              grid[row][col] = num;
              
              if (_solveSudoku(grid)) {
                return true;
              }
              
              grid[row][col] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }
  
  bool _isValidPlacement(List<List<int>> grid, int row, int col, int num) {
    // Check row
    for (int x = 0; x < 9; x++) {
      if (grid[row][x] == num) return false;
    }
    
    // Check column
    for (int x = 0; x < 9; x++) {
      if (grid[x][col] == num) return false;
    }
    
    // Check 3x3 box
    int startRow = row - row % 3;
    int startCol = col - col % 3;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (grid[i + startRow][j + startCol] == num) return false;
      }
    }
    
    return true;
  }
  
  int getCell(int row, int col) => _grid[row][col];
  
  void setCell(int row, int col, int value) {
    _grid[row][col] = value;
  }
  
  bool isOriginalCell(int row, int col) => _original[row][col];
  
  bool isValidMove(int row, int col, int num) {
    if (_original[row][col]) return false;
    
    final originalValue = _grid[row][col];
    _grid[row][col] = 0; // Temporarily clear cell
    
    final isValid = _isValidPlacement(_grid, row, col, num);
    
    _grid[row][col] = originalValue; // Restore original value
    return isValid;
  }
  
  bool isComplete() {
    for (int i = 0; i < 9; i++) {
      for (int j = 0; j < 9; j++) {
        if (_grid[i][j] == 0) return false;
      }
    }
    return true;
  }
  
  List<SudokuMove> getSolutionSteps() {
    final moves = <SudokuMove>[];
    final gridCopy = _grid.map((row) => row.toList()).toList();
    
    _getSolutionStepsRecursive(gridCopy, moves);
    
    return moves;
  }
  
  bool _getSolutionStepsRecursive(List<List<int>> grid, List<SudokuMove> moves) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (grid[row][col] == 0) {
          for (int num = 1; num <= 9; num++) {
            if (_isValidPlacement(grid, row, col, num)) {
              grid[row][col] = num;
              moves.add(SudokuMove(row, col, num));
              
              if (_getSolutionStepsRecursive(grid, moves)) {
                return true;
              }
              
              grid[row][col] = 0;
              moves.removeLast();
            }
          }
          return false;
        }
      }
    }
    return true;
  }
}

class SudokuMove {
  final int row;
  final int col;
  final int value;
  
  SudokuMove(this.row, this.col, this.value);
}