import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart';

import '../core/constants.dart';

/// Ambient animated background for the Hub screen.
/// Renders floating hex nodes, data-pulse lines between them, and a radar sweep.
/// Mounted as an IgnorePointer so it never intercepts Flutter UI events.
final class HubBackgroundGame extends FlameGame<World> {
  HubBackgroundGame() {
    pauseWhenBackgrounded = false;
  }

  static const int _nodeCount = 16;

  final List<_HexNode> _nodes = <_HexNode>[];

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;

    for (int i = 0; i < _nodeCount; i++) {
      final _HexNode node = _HexNode();
      _nodes.add(node);
      add(node);
    }

    add(_DataPulseLayer(nodes: _nodes));
    add(_RadarSweep());
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hex node — drifts slowly, bounces off edges
// ─────────────────────────────────────────────────────────────────────────────

final class _HexNode extends Component with HasGameReference<HubBackgroundGame> {
  _HexNode();

  late Vector2 _pos;
  late Vector2 _vel;
  late double _radius;
  late Color _color;
  late double _opacity;

  static final math.Random _rng = math.Random();

  @override
  Future<void> onLoad() async {
    final Vector2 screen = game.size;
    _pos = Vector2(
      _rng.nextDouble() * screen.x,
      _rng.nextDouble() * screen.y,
    );
    // Speed: 10–30 logical px/s
    final double speed = 10 + _rng.nextDouble() * 20;
    final double angle = _rng.nextDouble() * math.pi * 2;
    _vel = Vector2(math.cos(angle) * speed, math.sin(angle) * speed);
    _radius = 6 + _rng.nextDouble() * 10;
    _color = _rng.nextBool() ? CipherColors.accentGreen : CipherColors.accentCyan;
    _opacity = 0.08 + _rng.nextDouble() * 0.14;
  }

  Vector2 get pos => _pos;

  @override
  void update(double dt) {
    _pos += _vel * dt;

    final Vector2 screen = game.size;
    if (_pos.x < 0) {
      _pos.x = 0;
      _vel.x = _vel.x.abs();
    } else if (_pos.x > screen.x) {
      _pos.x = screen.x;
      _vel.x = -_vel.x.abs();
    }
    if (_pos.y < 0) {
      _pos.y = 0;
      _vel.y = _vel.y.abs();
    } else if (_pos.y > screen.y) {
      _pos.y = screen.y;
      _vel.y = -_vel.y.abs();
    }
  }

  @override
  void render(Canvas canvas) {
    final Paint fill = Paint()
      ..color = _color.withValues(alpha: _opacity * 0.4)
      ..style = PaintingStyle.fill;
    final Paint stroke = Paint()
      ..color = _color.withValues(alpha: _opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final Path hex = _hexPath(_pos, _radius);
    canvas.drawPath(hex, fill);
    canvas.drawPath(hex, stroke);
  }
}

Path _hexPath(Vector2 center, double r) {
  final Path path = Path();
  for (int i = 0; i < 6; i++) {
    final double angle = (i * 60 - 30) * math.pi / 180;
    final double x = center.x + r * math.cos(angle);
    final double y = center.y + r * math.sin(angle);
    i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
  }
  return path..close();
}

// ─────────────────────────────────────────────────────────────────────────────
// Data pulse layer — animates lines between nearby nodes
// ─────────────────────────────────────────────────────────────────────────────

final class _DataPulseLayer extends Component {
  _DataPulseLayer({required this.nodes});

  final List<_HexNode> nodes;
  final List<_Pulse> _pulses = <_Pulse>[];

  double _spawnTimer = 0;
  static const double _spawnInterval = 0.8;
  static const double _maxDist = 280;

  static final math.Random _rng = math.Random();

  @override
  void update(double dt) {
    _spawnTimer += dt;
    if (_spawnTimer >= _spawnInterval && nodes.length >= 2) {
      _spawnTimer = 0;
      _trySpawnPulse();
    }

    for (int i = _pulses.length - 1; i >= 0; i--) {
      _pulses[i].progress += dt / _pulses[i].duration;
      if (_pulses[i].progress >= 1.0) {
        _pulses.removeAt(i);
      }
    }
  }

  void _trySpawnPulse() {
    final int a = _rng.nextInt(nodes.length);
    int b = _rng.nextInt(nodes.length);
    if (b == a) b = (a + 1) % nodes.length;

    final Vector2 pa = nodes[a].pos;
    final Vector2 pb = nodes[b].pos;
    if (pa.distanceTo(pb) <= _maxDist) {
      _pulses.add(_Pulse(start: pa.clone(), end: pb.clone()));
    }
  }

  @override
  void render(Canvas canvas) {
    for (final _Pulse pulse in _pulses) {
      final double t = pulse.progress;
      // Fade in then out
      final double alpha = t < 0.5 ? t * 2 : (1 - t) * 2;
      final Paint paint = Paint()
        ..color = CipherColors.accentGreen.withValues(alpha: alpha * 0.25)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;

      // Animated segment travelling along the line
      final double segStart = (t - 0.3).clamp(0.0, 1.0);
      final double segEnd = (t + 0.3).clamp(0.0, 1.0);
      final Offset s = Offset(
        pulse.start.x + (pulse.end.x - pulse.start.x) * segStart,
        pulse.start.y + (pulse.end.y - pulse.start.y) * segStart,
      );
      final Offset e = Offset(
        pulse.start.x + (pulse.end.x - pulse.start.x) * segEnd,
        pulse.start.y + (pulse.end.y - pulse.start.y) * segEnd,
      );
      canvas.drawLine(s, e, paint);

      // Bright dot at leading edge
      final Paint dot = Paint()
        ..color = CipherColors.accentCyan.withValues(alpha: alpha * 0.5)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(e, 2.0, dot);
    }
  }
}

final class _Pulse {
  _Pulse({required this.start, required this.end})
      : duration = 1.0 + math.Random().nextDouble() * 1.5;
  final Vector2 start;
  final Vector2 end;
  final double duration;
  double progress = 0;
}

// ─────────────────────────────────────────────────────────────────────────────
// Radar sweep — slow rotating arc in bottom-left corner
// ─────────────────────────────────────────────────────────────────────────────

final class _RadarSweep extends Component with HasGameReference<HubBackgroundGame> {
  double _angle = 0;

  static const double _speed = 0.35; // rad/s
  static const double _radius = 160;

  @override
  void update(double dt) {
    _angle += _speed * dt;
    if (_angle > math.pi * 2) _angle -= math.pi * 2;
  }

  @override
  void render(Canvas canvas) {
    final Vector2 screen = game.size;
    final Offset center = Offset(0, screen.y);

    // Static circle rings
    final Paint ring = Paint()
      ..color = CipherColors.accentGreen.withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, _radius * 0.33, ring);
    canvas.drawCircle(center, _radius * 0.66, ring);
    canvas.drawCircle(center, _radius, ring);

    // Sweep arc (quarter-circle fan)
    final Paint sweep = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          CipherColors.accentGreen.withValues(alpha: 0.18),
          CipherColors.accentGreen.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: _radius))
      ..style = PaintingStyle.fill;

    const double sweepAngle = math.pi / 6; // 30° fan
    final Path path = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: _radius),
        _angle - sweepAngle,
        sweepAngle,
        false,
      )
      ..close();
    canvas.drawPath(path, sweep);

    // Leading edge line
    final Paint line = Paint()
      ..color = CipherColors.accentGreen.withValues(alpha: 0.22)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      center,
      Offset(
        center.dx + _radius * math.cos(_angle),
        center.dy + _radius * math.sin(_angle),
      ),
      line,
    );
  }
}
