import 'package:ciphergrid/logic/sudoku_engine.dart';
import 'package:ciphergrid/logic/sudoku_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final SudokuEngine engine = SudokuEngine();

  group('SudokuEngine — generateSolved()', () {
    test('produces a 9×9 board', () {
      final List<List<int>> board = engine.generateSolved();
      expect(board.length, equals(9));
      for (final List<int> row in board) {
        expect(row.length, equals(9));
      }
    });

    test('every cell is between 1 and 9', () {
      final List<List<int>> board = engine.generateSolved();
      for (final List<int> row in board) {
        for (final int val in row) {
          expect(val, inInclusiveRange(1, 9));
        }
      }
    });

    test('each row contains digits 1–9 exactly once', () {
      final List<List<int>> board = engine.generateSolved();
      for (final List<int> row in board) {
        expect(row.toSet(), equals(<int>{1, 2, 3, 4, 5, 6, 7, 8, 9}));
      }
    });

    test('each column contains digits 1–9 exactly once', () {
      final List<List<int>> board = engine.generateSolved();
      for (int c = 0; c < 9; c++) {
        final Set<int> col = <int>{
          for (int r = 0; r < 9; r++) board[r][c]
        };
        expect(col, equals(<int>{1, 2, 3, 4, 5, 6, 7, 8, 9}));
      }
    });

    test('each 3×3 box contains digits 1–9 exactly once', () {
      final List<List<int>> board = engine.generateSolved();
      for (int boxRow = 0; boxRow < 3; boxRow++) {
        for (int boxCol = 0; boxCol < 3; boxCol++) {
          final Set<int> box = <int>{};
          for (int r = boxRow * 3; r < boxRow * 3 + 3; r++) {
            for (int c = boxCol * 3; c < boxCol * 3 + 3; c++) {
              box.add(board[r][c]);
            }
          }
          expect(box, equals(<int>{1, 2, 3, 4, 5, 6, 7, 8, 9}));
        }
      }
    });

    test('SudokuValidator confirms board is valid', () {
      final List<List<int>> board = engine.generateSolved();
      expect(SudokuValidator.isBoardValid(board), isTrue);
    });

    test('generates different boards on each call (randomness)', () {
      final List<List<int>> a = engine.generateSolved();
      final List<List<int>> b = engine.generateSolved();
      // Flatten and compare — statistically near-impossible to be equal
      final List<int> flatA = a.expand((List<int> r) => r).toList();
      final List<int> flatB = b.expand((List<int> r) => r).toList();
      expect(flatA, isNot(equals(flatB)));
    });
  });

  group('SudokuEngine — generatePuzzle()', () {
    test('removes approximately the requested number of cells', () {
      const int blanks = 40;
      final List<List<int>> puzzle = engine.generatePuzzle(blanks);
      final int zeroes = puzzle
          .expand((List<int> r) => r)
          .where((int v) => v == 0)
          .length;
      // Allow ±10 tolerance due to symmetry and uniqueness constraints
      expect(zeroes, inInclusiveRange(blanks - 10, blanks + 10));
    });

    test('no cells are outside 0–9', () {
      final List<List<int>> puzzle = engine.generatePuzzle(40);
      for (final List<int> row in puzzle) {
        for (final int val in row) {
          expect(val, inInclusiveRange(0, 9));
        }
      }
    });

    test('given cells are always valid placements', () {
      final List<List<int>> solved = engine.generateSolved();
      final List<List<int>> puzzle = engine.generatePuzzle(40);

      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          if (puzzle[r][c] != 0) {
            expect(
              SudokuValidator.isValidPlacement(puzzle, r, c, puzzle[r][c]),
              isTrue,
              reason: 'Cell [$r][$c] = ${puzzle[r][c]} must be valid',
            );
          }
        }
      }

      // puzzle is generated separately; just check solved is a consistent ref
      expect(SudokuValidator.isBoardValid(solved), isTrue);
    });
  });

  group('SudokuValidator', () {
    test('isValidPlacement returns false for duplicate in same row', () {
      final List<List<int>> board =
          List<List<int>>.generate(9, (_) => List<int>.filled(9, 0));
      board[0][0] = 5;
      // Placing 5 in the same row should be invalid
      expect(SudokuValidator.isValidPlacement(board, 0, 3, 5), isFalse);
    });

    test('isValidPlacement returns false for duplicate in same column', () {
      final List<List<int>> board =
          List<List<int>>.generate(9, (_) => List<int>.filled(9, 0));
      board[0][0] = 3;
      expect(SudokuValidator.isValidPlacement(board, 4, 0, 3), isFalse);
    });

    test('isValidPlacement returns false for duplicate in same box', () {
      final List<List<int>> board =
          List<List<int>>.generate(9, (_) => List<int>.filled(9, 0));
      board[0][0] = 7;
      expect(SudokuValidator.isValidPlacement(board, 1, 1, 7), isFalse);
    });

    test('isBoardComplete returns false when zeros remain', () {
      final List<List<int>> board =
          List<List<int>>.generate(9, (_) => List<int>.filled(9, 1));
      board[4][4] = 0;
      expect(SudokuValidator.isBoardComplete(board), isFalse);
    });

    test('isBoardComplete returns true for full board', () {
      final List<List<int>> board = engine.generateSolved();
      expect(SudokuValidator.isBoardComplete(board), isTrue);
    });
  });
}
