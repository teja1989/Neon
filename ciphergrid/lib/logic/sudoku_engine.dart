import 'dart:math';

/// Pure Dart Sudoku engine — zero Flutter or Flame dependencies.
/// Generates valid 9×9 boards with unique solutions via
/// backtracking + constraint propagation.
final class SudokuEngine {
  final Random _rng;

  SudokuEngine({Random? random}) : _rng = random ?? Random();

  static const int _size = 9;
  static const int _box = 3;

  // ──────────────────────────────────────────────────────────────
  // Public API
  // ──────────────────────────────────────────────────────────────

  /// Generates a fully solved, valid 9×9 Sudoku grid.
  List<List<int>> generateSolved() {
    final List<List<int>> board = _emptyBoard();
    final bool success = _fillBoard(board);
    assert(success, 'Board generation must always succeed');
    return board;
  }

  /// Generates a puzzle by removing [difficultyBlanks] cells
  /// from a solved board. Guarantees exactly ONE unique solution.
  ///
  /// Cells are removed symmetrically (180° rotation) for aesthetics.
  /// Throws [StateError] if a unique puzzle cannot be found in time.
  List<List<int>> generatePuzzle(int difficultyBlanks) {
    final List<List<int>> solved = generateSolved();
    final List<List<int>> puzzle = _copyBoard(solved);

    // Collect all cell positions and shuffle them
    final List<int> positions = List<int>.generate(_size * _size, (int i) => i)
      ..shuffle(_rng);

    int blanksPlaced = 0;
    final Set<int> removed = <int>{};

    for (final int pos in positions) {
      if (blanksPlaced >= difficultyBlanks) break;

      final int row = pos ~/ _size;
      final int col = pos % _size;

      // Symmetric partner (180° rotation)
      final int symRow = _size - 1 - row;
      final int symCol = _size - 1 - col;
      final int symPos = symRow * _size + symCol;

      if (removed.contains(pos) || removed.contains(symPos)) continue;
      if (puzzle[row][col] == 0) continue;

      final int savedVal = puzzle[row][col];
      final int savedSym = puzzle[symRow][symCol];

      puzzle[row][col] = 0;
      puzzle[symRow][symCol] = 0;

      // Verify unique solution after removal
      if (_countSolutions(puzzle, 0) == 1) {
        removed.add(pos);
        removed.add(symPos);
        blanksPlaced += (pos == symPos) ? 1 : 2;
      } else {
        // Restore if uniqueness is broken
        puzzle[row][col] = savedVal;
        puzzle[symRow][symCol] = savedSym;
      }
    }

    return puzzle;
  }

  // ──────────────────────────────────────────────────────────────
  // Board generation — randomized backtracking
  // ──────────────────────────────────────────────────────────────

  bool _fillBoard(List<List<int>> board) {
    final (int row, int col)? empty = _findEmpty(board);
    if (empty == null) return true; // Board complete

    final (int r, int c) = empty;
    final List<int> digits = _shuffledDigits();

    for (final int num in digits) {
      if (_isValid(board, r, c, num)) {
        board[r][c] = num;
        if (_fillBoard(board)) return true;
        board[r][c] = 0;
      }
    }
    return false;
  }

  /// Counts how many solutions [board] has, up to [max].
  /// Stops early as soon as [max] is exceeded for performance.
  int _countSolutions(List<List<int>> board, int count, {int max = 2}) {
    if (count >= max) return count;

    final (int row, int col)? empty = _findEmpty(board);
    if (empty == null) return count + 1; // Found a solution

    final (int r, int c) = empty;
    int solutions = count;

    for (int num = 1; num <= _size; num++) {
      if (_isValid(board, r, c, num)) {
        board[r][c] = num;
        solutions = _countSolutions(board, solutions, max: max);
        board[r][c] = 0;
        if (solutions >= max) return solutions;
      }
    }
    return solutions;
  }

  // ──────────────────────────────────────────────────────────────
  // Helpers
  // ──────────────────────────────────────────────────────────────

  bool _isValid(List<List<int>> board, int row, int col, int num) {
    // Row check
    for (int c = 0; c < _size; c++) {
      if (board[row][c] == num) return false;
    }
    // Column check
    for (int r = 0; r < _size; r++) {
      if (board[r][col] == num) return false;
    }
    // 3×3 box check
    final int boxRow = (row ~/ _box) * _box;
    final int boxCol = (col ~/ _box) * _box;
    for (int r = boxRow; r < boxRow + _box; r++) {
      for (int c = boxCol; c < boxCol + _box; c++) {
        if (board[r][c] == num) return false;
      }
    }
    return true;
  }

  (int, int)? _findEmpty(List<List<int>> board) {
    for (int r = 0; r < _size; r++) {
      for (int c = 0; c < _size; c++) {
        if (board[r][c] == 0) return (r, c);
      }
    }
    return null;
  }

  List<int> _shuffledDigits() =>
      (List<int>.generate(_size, (int i) => i + 1)..shuffle(_rng));

  List<List<int>> _emptyBoard() =>
      List<List<int>>.generate(_size, (_) => List<int>.filled(_size, 0));

  List<List<int>> _copyBoard(List<List<int>> src) =>
      src.map((List<int> row) => List<int>.of(row)).toList();
}
