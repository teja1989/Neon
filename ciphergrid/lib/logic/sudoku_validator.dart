/// Stateless Sudoku validation utilities.
/// Pure Dart — no Flutter or Flame dependencies.
abstract final class SudokuValidator {
  static const int _size = 9;
  static const int _box = 3;

  /// Returns true if placing [num] at ([row],[col]) on [board] is valid.
  /// Does not mutate the board.
  static bool isValidPlacement(
    List<List<int>> board,
    int row,
    int col,
    int num,
  ) {
    // Row
    for (int c = 0; c < _size; c++) {
      if (c != col && board[row][c] == num) return false;
    }
    // Column
    for (int r = 0; r < _size; r++) {
      if (r != row && board[r][col] == num) return false;
    }
    // 3×3 box
    final int boxRow = (row ~/ _box) * _box;
    final int boxCol = (col ~/ _box) * _box;
    for (int r = boxRow; r < boxRow + _box; r++) {
      for (int c = boxCol; c < boxCol + _box; c++) {
        if ((r != row || c != col) && board[r][c] == num) return false;
      }
    }
    return true;
  }

  /// Returns true when every cell is filled (no zeros remain).
  static bool isBoardComplete(List<List<int>> board) {
    for (int r = 0; r < _size; r++) {
      for (int c = 0; c < _size; c++) {
        if (board[r][c] == 0) return false;
      }
    }
    return true;
  }

  /// Validates an entire solved board for correctness.
  static bool isBoardValid(List<List<int>> board) {
    for (int r = 0; r < _size; r++) {
      for (int c = 0; c < _size; c++) {
        final int val = board[r][c];
        if (val < 1 || val > _size) return false;
        if (!isValidPlacement(board, r, c, val)) return false;
      }
    }
    return true;
  }
}
