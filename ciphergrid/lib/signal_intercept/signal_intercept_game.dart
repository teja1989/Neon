import 'dart:math' as math;
import 'package:flame/components.dart' show World;
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'components/data_transport.dart';
import 'components/radar_background.dart';
import 'components/runway_lane.dart';
import 'providers/signal_intercept_provider.dart';
import 'signal_intercept_state.dart';

/// The Signal Intercept Flame game.
/// Player drags paths from incoming Data Transport entities to runway lanes.
final class SignalInterceptGame extends FlameGame<World>
    with PanDetector, HasCollisionDetection {
  SignalInterceptGame({required this.ref});

  final WidgetRef ref;

  final math.Random _rng = math.Random();

  // Runway lanes
  final List<RunwayLane> _lanes = <RunwayLane>[];

  // Active entities (id → component)
  final Map<int, DataTransport> _entities = <int, DataTransport>{};
  int _nextEntityId = 0;

  // In-progress drag state
  DataTransport? _dragTarget;
  final List<Vector2> _activePath = <Vector2>[];

  // Timers
  double _spawnTimer = 0.0;
  double _secondTimer = 0.0;

  static const int _laneCount = 4;
  static const double _laneHeight = 48.0;

  @override
  Color backgroundColor() => const Color(0xFF030810);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Radar background fills the whole canvas
    await add(
      RadarBackground(size: size),
    );

    // 4 runway lanes centered
    final double centerY = size.y / 2;
    for (int i = 0; i < _laneCount; i++) {
      final RunwayLane lane = RunwayLane(
        laneIndex: i,
        screenWidth: size.x,
        laneHeight: _laneHeight,
        centerY: centerY,
      );
      _lanes.add(lane);
      await add(lane);
    }

    ref.read(signalInterceptProvider.notifier).startGame();
  }

  // ─────────────────────────────────────────────────────────────
  // Game loop
  // ─────────────────────────────────────────────────────────────

  @override
  void update(double dt) {
    super.update(dt);

    final SignalInterceptState s = ref.read(signalInterceptProvider);
    if (!s.isActive) return;

    // Tick 1-second intervals for difficulty scaling
    _secondTimer += dt;
    if (_secondTimer >= 1.0) {
      _secondTimer -= 1.0;
      ref.read(signalInterceptProvider.notifier).tickSecond();
    }

    // Spawn new entities
    _spawnTimer += dt;
    final double interval =
        ref.read(signalInterceptProvider).spawnInterval;
    if (_spawnTimer >= interval) {
      _spawnTimer = 0.0;
      _spawnEntity();
    }
  }

  // ─────────────────────────────────────────────────────────────
  // Entity spawning
  // ─────────────────────────────────────────────────────────────

  void _spawnEntity() {
    final double velocity =
        ref.read(signalInterceptProvider).entityVelocity;
    final Vector2 spawnPos = _randomEdgePosition();
    final int id = _nextEntityId++;

    final DataTransport entity = DataTransport(
      id: id,
      spawnPosition: spawnPos,
      centerPoint: size / 2,
      velocity: velocity,
      onGuided: () => _onEntityGuided(id),
      onMissed: () => _onEntityMissed(id),
    );

    _entities[id] = entity;
    add(entity);
  }

  Vector2 _randomEdgePosition() {
    final double w = size.x;
    final double h = size.y;
    final int edge = _rng.nextInt(4); // 0=top 1=right 2=bottom 3=left
    switch (edge) {
      case 0:
        return Vector2(_rng.nextDouble() * w, -22);
      case 1:
        return Vector2(w + 22, _rng.nextDouble() * h);
      case 2:
        return Vector2(_rng.nextDouble() * w, h + 22);
      case 3:
      default:
        return Vector2(-22, _rng.nextDouble() * h);
    }
  }

  void _onEntityGuided(int id) {
    _entities.remove(id);
    ref.read(signalInterceptProvider.notifier).onSignalGuided();
  }

  void _onEntityMissed(int id) {
    _entities.remove(id);
    ref.read(signalInterceptProvider.notifier).onSignalMissed();
  }

  // ─────────────────────────────────────────────────────────────
  // PanDetector — player draws guidance paths
  // ─────────────────────────────────────────────────────────────

  @override
  void onPanStart(DragStartInfo info) {
    final Vector2 pos = info.eventPosition.widget;
    // Check if pan started on an entity
    for (final DataTransport entity in _entities.values) {
      if (entity.containsPoint(pos)) {
        _dragTarget = entity;
        _activePath
          ..clear()
          ..add(pos.clone());
        return;
      }
    }
    _dragTarget = null;
    _activePath.clear();
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (_dragTarget == null) return;
    _activePath.add(info.eventPosition.widget.clone());
  }

  @override
  void onPanEnd(DragEndInfo info) {
    final DataTransport? target = _dragTarget;
    if (target == null || _activePath.isEmpty) {
      _activePath.clear();
      _dragTarget = null;
      return;
    }

    // Check if path ends near any runway lane
    final Vector2 endPt = _activePath.last;
    RunwayLane? nearestLane;
    double nearestDist = double.infinity;

    for (final RunwayLane lane in _lanes) {
      final double laneScreenY = lane.position.y + lane.size.y / 2;
      final double laneRightX = lane.position.x + lane.size.x;
      final double dist = (endPt - Vector2(laneRightX, laneScreenY)).length;
      if (dist < nearestDist) {
        nearestDist = dist;
        nearestLane = lane;
      }
    }

    if (nearestLane != null && nearestDist < 80) {
      // Build final path: drawn path → lane dock point
      final double dockY = nearestLane.position.y + nearestLane.size.y / 2;
      final double dockX = nearestLane.position.x + nearestLane.size.x;
      _activePath.add(Vector2(dockX, dockY));

      target.assignGuidedPath(_activePath);
    }

    // Clear active path — entity owns a copy if assigned
    _activePath.clear();
    _dragTarget = null;
  }

  // ─────────────────────────────────────────────────────────────
  // Render the live drag path on top of everything
  // ─────────────────────────────────────────────────────────────

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (_dragTarget != null && _activePath.length > 1) {
      _renderDragPath(canvas);
    }
  }

  void _renderDragPath(Canvas canvas) {
    final Paint paint = Paint()
      ..color = const Color(0xFF00FFA3).withAlpha(200)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final Path path = Path();
    path.moveTo(_activePath.first.x, _activePath.first.y);
    for (int i = 1; i < _activePath.length; i++) {
      path.lineTo(_activePath[i].x, _activePath[i].y);
    }
    canvas.drawPath(path, paint);

    // Glowing dashes along path
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF00FFA3).withAlpha(60)
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke,
    );
  }
}
