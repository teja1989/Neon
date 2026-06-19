import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Represents an incoming Data Transport entity on the radar screen.
///
/// States:
/// - Spawned at a random edge, drifting toward center at [velocity] px/s.
/// - When player drags to assign a [guidedPath], it follows that polyline.
/// - On arrival at lane: calls [onGuided]. On reaching center without
///   guidance: calls [onMissed]. Path memory is freed on both outcomes.
final class DataTransport extends PositionComponent {
  DataTransport({
    required this.id,
    required Vector2 spawnPosition,
    required this.centerPoint,
    required this._velocity,
    required this.onGuided,
    required this.onMissed,
  }) : super(position: spawnPosition, size: Vector2.all(22));

  final int id;
  final Vector2 centerPoint;
  final VoidCallback onGuided;
  final VoidCallback onMissed;

  double _velocity;
  bool _isGuided = false;
  bool _isDone = false;
  List<Vector2>? _guidedPath;   // polyline from player drag
  int _pathIndex = 0;

  double _pulseTimer = 0.0;
  double _pulseAlpha = 1.0;

  static const Color _entityColor = Color(0xFF00F3FF);
  static const Color _guidedColor = Color(0xFF39FF14);
  static const double _hitRadius = 18.0;

  void setVelocity(double v) => _velocity = v;

  /// Assigns a player-drawn polyline path to follow.
  /// The path list is owned by this component and freed on completion.
  void assignGuidedPath(List<Vector2> path) {
    _guidedPath = List<Vector2>.of(path); // defensive copy; original is cleared
    _isGuided = true;
    _pathIndex = 0;
  }

  @override
  bool containsPoint(Vector2 point) =>
      (center - point).length <= _hitRadius;

  @override
  void update(double dt) {
    super.update(dt);
    if (_isDone) return;

    _pulseTimer += dt;
    _pulseAlpha = 0.5 + 0.5 * (0.5 + 0.5 * math.sin(_pulseTimer * math.pi * 3));

    if (_isGuided && _guidedPath != null) {
      _followPath(dt);
    } else {
      _driftToCenter(dt);
    }
  }

  void _driftToCenter(double dt) {
    final Vector2 dir = (centerPoint - center).normalized();
    position += dir * _velocity * dt;

    // Check if reached center — MISSED
    if ((center - centerPoint).length < 15) {
      _markDone();
      onMissed();
    }
  }

  void _followPath(double dt) {
    final List<Vector2>? path = _guidedPath;
    if (path == null || _pathIndex >= path.length) {
      _markDone();
      onGuided();
      return;
    }

    final Vector2 target = path[_pathIndex];
    final Vector2 dir = (target - center);
    final double dist = dir.length;
    final double step = _velocity * 1.4 * dt;

    if (dist <= step) {
      position = target - size / 2;
      _pathIndex++;
      if (_pathIndex >= path.length) {
        _markDone();
        onGuided();
      }
    } else {
      position += dir.normalized() * step;
    }
  }

  void _markDone() {
    _isDone = true;
    _guidedPath = null; // ← free path memory immediately
    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final double r = size.x / 2;
    final Offset c = Offset(r, r);
    final Color baseColor = _isGuided ? _guidedColor : _entityColor;

    // Outer glow ring
    canvas.drawCircle(
      c,
      r + 4,
      Paint()
        ..color = baseColor.withAlpha((50 * _pulseAlpha).toInt())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Body
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = baseColor.withAlpha((200 * _pulseAlpha).toInt()),
    );

    // Signal icon lines
    canvas.drawLine(
      Offset(r - 5, r),
      Offset(r + 5, r),
      Paint()..color = const Color(0xFF0A0E17)..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(r, r - 5),
      Offset(r, r + 5),
      Paint()..color = const Color(0xFF0A0E17)..strokeWidth = 2,
    );
  }
}
