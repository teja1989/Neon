import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Animated neon green (#00FFA3) glow cursor that highlights the selected cell.
/// Uses a pulsing alpha animation for a scanner/targeting aesthetic.
final class SelectionCursor extends PositionComponent {
  SelectionCursor({required this.cellSize})
      : super(size: Vector2.all(cellSize));

  final double cellSize;

  double _glowAlpha = 0.0;
  double _pulseTime = 0.0;
  bool _isAnimating = false;

  static const Color _glowColor = Color(0xFF00FFA3);
  static const double _borderWidth = 2.0;

  /// Triggers the glow animation. Called each time a new cell is selected.
  void animateGlow() {
    _glowAlpha = 1.0;
    _pulseTime = 0.0;
    _isAnimating = true;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_isAnimating) return;

    _pulseTime += dt;
    // Pulse: sin wave between 0.4 and 1.0 alpha
    _glowAlpha = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(_pulseTime * math.pi * 2));
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (_glowAlpha <= 0.0) return;

    final Color glowColor = _glowColor.withAlpha((_glowAlpha * 255).toInt());

    // Outer glow (blurred rectangle simulation via multiple strokes)
    for (double blur = 6; blur >= 0; blur -= 2) {
      canvas.drawRect(
        Rect.fromLTWH(
          -blur / 2,
          -blur / 2,
          cellSize + blur,
          cellSize + blur,
        ),
        Paint()
          ..color = glowColor.withAlpha(((_glowAlpha * 60) * (blur / 6)).toInt())
          ..style = PaintingStyle.stroke
          ..strokeWidth = _borderWidth + blur * 0.5,
      );
    }

    // Sharp inner border
    canvas.drawRect(
      Rect.fromLTWH(0, 0, cellSize, cellSize),
      Paint()
        ..color = glowColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = _borderWidth,
    );
  }
}
