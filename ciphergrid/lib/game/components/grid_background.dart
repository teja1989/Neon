import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Renders the static 9×9 grid lines into a pre-rasterized [Picture].
/// This ensures static lines are NOT redrawn at 60fps — only drawn once
/// and composited cheaply by Impeller/skwasm on every frame.
final class GridBackground extends PositionComponent {
  GridBackground({
    required this.boardSize,
    required this.cellSize,
    required super.position,
  }) : super(size: Vector2.all(boardSize));

  final double boardSize;
  final double cellSize;

  ui.Picture? _cachedPicture;

  static const Color _cellBorder = Color(0xFF1E2D22);
  static const Color _boxBorder = Color(0xFF00F3FF);
  static const Color _bgCell = Color(0xFF0D1117);
  static const Color _bgBox = Color(0xFF0F1419);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _buildPicture();
  }

  /// Builds the static grid picture once. Called on load and on resize.
  void _buildPicture() {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    _drawBoxBackgrounds(canvas);
    _drawCellLines(canvas);
    _drawBoxLines(canvas);
    _drawBorder(canvas);

    _cachedPicture = recorder.endRecording();
  }

  void _drawBoxBackgrounds(Canvas canvas) {
    final Paint evenPaint = Paint()..color = _bgCell;
    final Paint oddPaint = Paint()..color = _bgBox;

    for (int boxRow = 0; boxRow < 3; boxRow++) {
      for (int boxCol = 0; boxCol < 3; boxCol++) {
        final bool isOdd = (boxRow + boxCol).isOdd;
        final Paint paint = isOdd ? oddPaint : evenPaint;
        canvas.drawRect(
          Rect.fromLTWH(
            boxCol * cellSize * 3,
            boxRow * cellSize * 3,
            cellSize * 3,
            cellSize * 3,
          ),
          paint,
        );
      }
    }
  }

  void _drawCellLines(Canvas canvas) {
    final Paint linePaint = Paint()
      ..color = _cellBorder
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    for (int i = 1; i < 9; i++) {
      if (i % 3 == 0) continue; // skip box lines — drawn separately
      final double pos = i * cellSize;
      // Horizontal
      canvas.drawLine(Offset(0, pos), Offset(boardSize, pos), linePaint);
      // Vertical
      canvas.drawLine(Offset(pos, 0), Offset(pos, boardSize), linePaint);
    }
  }

  void _drawBoxLines(Canvas canvas) {
    final Paint boxPaint = Paint()
      ..color = _boxBorder
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (int i = 3; i < 9; i += 3) {
      final double pos = i * cellSize;
      canvas.drawLine(Offset(0, pos), Offset(boardSize, pos), boxPaint);
      canvas.drawLine(Offset(pos, 0), Offset(pos, boardSize), boxPaint);
    }
  }

  void _drawBorder(Canvas canvas) {
    final Paint borderPaint = Paint()
      ..color = _boxBorder
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, boardSize, boardSize),
      borderPaint,
    );
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (_cachedPicture != null) {
      canvas.drawPicture(_cachedPicture!);
    }
  }
}
