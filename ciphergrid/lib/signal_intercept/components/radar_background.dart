import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Radar sweep background — rotating green arc over concentric grid circles.
/// The static grid is pre-rendered into a [ui.Picture]; only the sweep
/// angle changes per frame, avoiding full redraws of static elements.
final class RadarBackground extends PositionComponent {
  RadarBackground({required super.size});

  double _sweepAngle = 0.0;
  ui.Picture? _staticPicture;

  static const Color _gridColor = Color(0xFF0D3320);
  static const Color _sweepColor = Color(0xFF00F3FF);
  static const Color _centerColor = Color(0xFF39FF14);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _buildStaticPicture();
  }

  void _buildStaticPicture() {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    final double cx = size.x / 2;
    final double cy = size.y / 2;
    final double maxR = math.min(cx, cy);

    // Concentric circles
    final Paint ringPaint = Paint()
      ..color = _gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 1; i <= 4; i++) {
      canvas.drawCircle(
        Offset(cx, cy),
        maxR * (i / 4),
        ringPaint,
      );
    }

    // Radial spokes every 30°
    for (int deg = 0; deg < 360; deg += 30) {
      final double rad = deg * math.pi / 180;
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + math.cos(rad) * maxR, cy + math.sin(rad) * maxR),
        Paint()
          ..color = _gridColor.withAlpha(120)
          ..strokeWidth = 0.5,
      );
    }

    // Center dot
    canvas.drawCircle(
      Offset(cx, cy),
      6,
      Paint()..color = _centerColor,
    );
    canvas.drawCircle(
      Offset(cx, cy),
      10,
      Paint()
        ..color = _centerColor.withAlpha(60)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    _staticPicture = recorder.endRecording();
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Full rotation in ~3 seconds
    _sweepAngle = (_sweepAngle + dt * (2 * math.pi / 3)) % (2 * math.pi);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final double cx = size.x / 2;
    final double cy = size.y / 2;
    final double maxR = math.min(cx, cy);

    // Static grid picture
    if (_staticPicture != null) {
      canvas.drawPicture(_staticPicture!);
    }

    // Dynamic rotating sweep arc
    final Paint sweepPaint = Paint()
      ..shader = ui.Gradient.sweep(
        Offset(cx, cy),
        <Color>[
          _sweepColor.withAlpha(0),
          _sweepColor.withAlpha(90),
        ],
        <double>[0.0, 1.0],
        TileMode.clamp,
        _sweepAngle - (math.pi / 3),
        _sweepAngle,
      )
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(cx, cy), maxR, sweepPaint);

    // Bright sweep leading edge
    final double edgeX = cx + math.cos(_sweepAngle) * maxR;
    final double edgeY = cy + math.sin(_sweepAngle) * maxR;
    canvas.drawLine(
      Offset(cx, cy),
      Offset(edgeX, edgeY),
      Paint()
        ..color = _sweepColor.withAlpha(200)
        ..strokeWidth = 2.0,
    );
  }
}
