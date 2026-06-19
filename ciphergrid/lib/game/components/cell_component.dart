import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/painting.dart';

/// A single Sudoku cell rendered on the Flame canvas.
/// Handles its own state-driven rendering (given, player, error, locked).
final class CellComponent extends PositionComponent with TapCallbacks {
  CellComponent({
    required this.index,
    required this.row,
    required this.col,
    required this.cellSize,
    required this.onTapped,
    required super.position,
  }) : super(size: Vector2.all(cellSize));

  final int index;
  final int row;
  final int col;
  final double cellSize;
  final void Function(int index) onTapped;

  int _value = 0;
  bool _isGiven = false;
  bool _isError = false;
  bool _isLocked = false;

  static const Color _textGiven = Color(0xFF00F3FF);
  static const Color _textPlayer = Color(0xFF39FF14);
  static const Color _textError = Color(0xFFFF003C);
  static const Color _errorBg = Color(0xFF2A0008);

  void updateState({
    required int value,
    required bool isGiven,
    required bool isError,
    required bool isLocked,
  }) {
    _value = value;
    _isGiven = isGiven;
    _isError = isError;
    _isLocked = isLocked;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Error background flash
    if (_isError) {
      canvas.drawRect(
        Rect.fromLTWH(1, 1, cellSize - 2, cellSize - 2),
        Paint()..color = _errorBg,
      );
    }

    if (_value == 0) return;

    // Choose text colour based on state
    final Color textColor = _isError
        ? _textError
        : _isGiven
            ? _textGiven
            : _textPlayer;

    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: '$_value',
        style: TextStyle(
          color: textColor,
          fontSize: cellSize * 0.48,
          fontWeight: _isGiven ? FontWeight.w700 : FontWeight.w500,
          fontFamily: 'JetBrains Mono',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final Offset center = Offset(
      (cellSize - painter.width) / 2,
      (cellSize - painter.height) / 2,
    );
    painter.paint(canvas, center);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!_isLocked && !_isGiven) {
      onTapped(index);
    }
  }
}
