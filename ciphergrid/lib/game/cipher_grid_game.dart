import 'package:flame/components.dart' show World;
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart';

import '../logic/models/game_state.dart';
import 'bridge/game_bridge.dart';
import 'components/cell_component.dart';
import 'components/grid_background.dart';
import 'components/selection_cursor.dart';

/// The main Flame game that renders the 9×9 Sudoku grid.
/// All static visuals are pre-rendered; only dynamic elements re-paint.
final class CipherGridGame extends FlameGame<World> with TapCallbacks {
  CipherGridGame({required this.bridge});

  /// Bridge for communicating with Riverpod/Flutter widget tree.
  final GameBridge bridge;

  static const int _gridSize = 9;
  static const double _padding = 8.0;

  late final double _cellSize;
  late final double _boardSize;
  late final Vector2 _boardOrigin;

  late final GridBackground _gridBackground;
  late final SelectionCursor _selectionCursor;
  final List<CellComponent> _cells = <CellComponent>[];

  @override
  Color backgroundColor() => const Color(0xFF0A0E17);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _calculateLayout();
    _addBackground();
    _addSelectionCursor();
    _addCells();
    _listenToBridgeSelection();
  }

  void _calculateLayout() {
    final double shortSide =
        (size.x < size.y ? size.x : size.y) - _padding * 2;
    _boardSize = shortSide;
    _cellSize = _boardSize / _gridSize;
    _boardOrigin = Vector2(
      (size.x - _boardSize) / 2,
      (size.y - _boardSize) / 2,
    );
  }

  void _addBackground() {
    _gridBackground = GridBackground(
      boardSize: _boardSize,
      cellSize: _cellSize,
      position: _boardOrigin,
    );
    add(_gridBackground);
  }

  void _addSelectionCursor() {
    _selectionCursor = SelectionCursor(cellSize: _cellSize);
    _selectionCursor.position = Vector2(-999, -999); // off-screen initially
    add(_selectionCursor);
  }

  void _addCells() {
    for (int row = 0; row < _gridSize; row++) {
      for (int col = 0; col < _gridSize; col++) {
        final int index = row * _gridSize + col;
        final CellComponent cell = CellComponent(
          index: index,
          row: row,
          col: col,
          cellSize: _cellSize,
          position: _boardOrigin +
              Vector2(col * _cellSize, row * _cellSize),
          onTapped: _onCellTapped,
        );
        _cells.add(cell);
        add(cell);
      }
    }
  }

  void _listenToBridgeSelection() {
    bridge.selectedIndex.addListener(() {
      final int? idx = bridge.selectedIndex.value;
      if (idx == null) {
        _selectionCursor.position = Vector2(-999, -999);
      } else {
        final int row = idx ~/ _gridSize;
        final int col = idx % _gridSize;
        _selectionCursor.position =
            _boardOrigin + Vector2(col * _cellSize, row * _cellSize);
        _selectionCursor.animateGlow();
      }
    });
  }

  void _onCellTapped(int index) {
    bridge.onCellTapped(index);
  }

  /// Updates all cells when a new [GameState] is pushed from Riverpod.
  void updateBoard(GameState state) {
    if (state.activeBoard.isEmpty) return;

    for (int i = 0; i < _cells.length; i++) {
      final int row = i ~/ _gridSize;
      final int col = i % _gridSize;
      final int val = state.activeBoard[row][col];
      final int solved = state.solvedBoard[row][col];
      final bool given = state.isGiven[row][col];
      final bool isError = !given && val != 0 && val != solved;
      _cells[i].updateState(
        value: val,
        isGiven: given,
        isError: isError,
        isLocked: state.isLocked,
      );
    }
  }
}
