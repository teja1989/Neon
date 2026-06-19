import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/game_mode.dart';
import '../../logic/models/game_state.dart';

/// HUD bar displayed above the Flame canvas.
/// Renders timer and strike indicators depending on game mode.
final class HudOverlay extends StatelessWidget {
  const HudOverlay({super.key, required this.gameState});

  final GameState gameState;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CipherColors.bgCharcoal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: <Widget>[
          // ── Mode badge ─────────────────────────────────────
          _ModeBadge(mode: gameState.mode),
          const Spacer(),
          // ── Timer (Escape) or Strike count (Stealth) ───────
          if (gameState.mode == GameMode.escape)
            _TimerDisplay(seconds: gameState.timerSeconds)
          else
            _StrikeIndicator(count: gameState.mistakeCount),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────

final class _ModeBadge extends StatelessWidget {
  const _ModeBadge({required this.mode});

  final GameMode mode;

  @override
  Widget build(BuildContext context) {
    final String label =
        mode == GameMode.stealth ? 'STEALTH' : 'ESCAPE';
    final Color color =
        mode == GameMode.stealth ? CipherColors.accentGreen : CipherColors.accentCyan;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 3,
        ),
      ),
    );
  }
}

/// Countdown or count-up timer display.
final class _TimerDisplay extends StatelessWidget {
  const _TimerDisplay({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final int m = seconds ~/ 60;
    final int s = seconds % 60;
    final String label =
        '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';

    final bool isWarning = seconds <= 60;

    return Text(
      label,
      style: TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: isWarning ? CipherColors.strikeRed : CipherColors.accentCyan,
        letterSpacing: 3,
      ),
    );
  }
}

/// Strike indicator showing filled/empty dots for Stealth mode.
final class _StrikeIndicator extends StatelessWidget {
  const _StrikeIndicator({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Text(
          'STRIKES: ',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 11,
            color: CipherColors.textSecondary,
            letterSpacing: 2,
          ),
        ),
        for (int i = 0; i < CipherConstants.maxStrikes; i++)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Icon(
              Icons.circle,
              size: 14,
              color: i < count
                  ? CipherColors.strikeRed
                  : CipherColors.textSecondary.withAlpha(80),
            ),
          ),
      ],
    );
  }
}
