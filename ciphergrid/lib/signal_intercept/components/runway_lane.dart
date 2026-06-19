import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Renders 4 parallel horizontal docking lanes in the center of the viewport.
/// Entities must be guided to these lanes to score.
final class RunwayLane extends PositionComponent {
  RunwayLane({
    required this.laneIndex,
    required double screenWidth,
    required double laneHeight,
    required double centerY,
  }) : super(
          size: Vector2(screenWidth * 0.4, laneHeight),
          position: Vector2(
            screenWidth * 0.3,
            centerY - (laneHeight * 2) + (laneIndex * laneHeight),
          ),
        );

  final int laneIndex;

  static const Color _laneColor = Color(0xFF39FF14);
  static const Color _dockColor = Color(0xFF00FFA3);

  /// Returns the world-space center Y of this lane.
  double get worldCenterY => position.y + size.y / 2;

  /// Returns the world-space docking X (right edge of lane).
  double get dockX => position.x + size.x;

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final double w = size.x;
    final double h = size.y;

    // Lane background
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.3, w, h * 0.4),
      Paint()..color = _laneColor.withAlpha(15),
    );

    // Center line
    canvas.drawLine(
      Offset(0, h / 2),
      Offset(w, h / 2),
      Paint()
        ..color = _laneColor.withAlpha(180)
        ..strokeWidth = 1.5,
    );

    // Docking marker (right end chevron)
    final double mx = w - 12;
    final double my = h / 2;
    for (double offset = 0; offset < 12; offset += 6) {
      canvas.drawLine(
        Offset(mx - offset, my - 8),
        Offset(mx - offset + 6, my),
        Paint()
          ..color = _dockColor.withAlpha(200)
          ..strokeWidth = 2,
      );
      canvas.drawLine(
        Offset(mx - offset, my + 8),
        Offset(mx - offset + 6, my),
        Paint()
          ..color = _dockColor.withAlpha(200)
          ..strokeWidth = 2,
      );
    }

    // Lane label
    final TextPainter label = TextPainter(
      text: TextSpan(
        text: 'LANE-${laneIndex + 1}',
        style: TextStyle(
          color: _laneColor.withAlpha(120),
          fontSize: 9,
          fontFamily: 'JetBrains Mono',
          letterSpacing: 2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(4, 2));
  }
}
