import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../ui/providers/player_stats_provider.dart';
import 'providers/signal_intercept_provider.dart';
import 'signal_intercept_game.dart';
import 'signal_intercept_state.dart';

/// Full-screen Signal Intercept game screen with live HUD overlay.
final class SignalInterceptScreen extends ConsumerStatefulWidget {
  const SignalInterceptScreen({super.key});

  @override
  ConsumerState<SignalInterceptScreen> createState() =>
      _SignalInterceptScreenState();
}

final class _SignalInterceptScreenState
    extends ConsumerState<SignalInterceptScreen> {
  late final SignalInterceptGame _game;
  bool _resultRecorded = false;

  @override
  void initState() {
    super.initState();
    _game = SignalInterceptGame(ref: ref);
  }

  @override
  Widget build(BuildContext context) {
    final SignalInterceptState state = ref.watch(signalInterceptProvider);

    // Record result once when game ends
    if (state.isGameOver && !_resultRecorded) {
      _resultRecorded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(playerStatsProvider.notifier).recordSignalResult(
              signalsGuided: state.signalsGuided,
              dataFragmentsEarned: state.dataFragments,
              won: state.isWon,
            );
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFF030810),
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            // Flame canvas fills the screen
            GameWidget<SignalInterceptGame>(game: _game),

            // Top HUD
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _SignalHUD(state: state),
            ),

            // Game over / win overlay
            if (state.isGameOver)
              _GameOverOverlay(
                state: state,
                onRetry: () {
                  setState(() => _resultRecorded = false);
                  _game.removeAll(_game.children.toList());
                  ref.read(signalInterceptProvider.notifier).startGame();
                },
                onExit: () => Navigator.of(context).pop(),
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HUD overlay
// ─────────────────────────────────────────────────────────────────────────────

final class _SignalHUD extends StatelessWidget {
  const _SignalHUD({required this.state});
  final SignalInterceptState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withAlpha(160),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: <Widget>[
          // Mode badge
          _hudChip('SIGNAL INTERCEPT', CipherColors.accentCyan),
          const Spacer(),
          // Guided count
          _hudStat('GUIDED', '${state.signalsGuided}/${SignalInterceptState.winTarget}',
              CipherColors.accentGreen),
          const SizedBox(width: 20),
          // Fragments
          _hudStat('FRAGS', '+${state.dataFragments}', CipherColors.accentCyan),
          const SizedBox(width: 20),
          // Strikes
          _StrikeRow(strikes: state.strikes),
          const SizedBox(width: 20),
          // Difficulty
          _hudStat('LVL', '${state.difficultyLevel}', CipherColors.accentGreen),
        ],
      ),
    );
  }

  Widget _hudChip(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(border: Border.all(color: color, width: 1)),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 2,
          ),
        ),
      );

  Widget _hudStat(String label, String value, Color color) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 8,
              color: CipherColors.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
        ],
      );
}

final class _StrikeRow extends StatelessWidget {
  const _StrikeRow({required this.strikes});
  final int strikes;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Text(
          'STRIKES ',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 8,
            color: CipherColors.textSecondary,
            letterSpacing: 1.5,
          ),
        ),
        for (int i = 0; i < SignalInterceptState.maxStrikes; i++)
          Padding(
            padding: const EdgeInsets.only(left: 3),
            child: Icon(
              Icons.circle,
              size: 10,
              color: i < strikes
                  ? CipherColors.strikeRed
                  : CipherColors.textSecondary.withAlpha(60),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Game Over / Win overlay
// ─────────────────────────────────────────────────────────────────────────────

final class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({
    required this.state,
    required this.onRetry,
    required this.onExit,
  });

  final SignalInterceptState state;
  final VoidCallback onRetry;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final bool won = state.isWon;
    final Color accent =
        won ? CipherColors.accentGreen : CipherColors.strikeRed;

    return Container(
      color: Colors.black.withAlpha(210),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              won ? '✓ SIGNAL SECURED' : '⚠ SIGNAL LOST',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: accent,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 24),
            _statRow('SIGNALS GUIDED', '${state.signalsGuided}',
                CipherColors.accentCyan),
            _statRow('SIGNALS MISSED', '${state.signalsMissed}',
                CipherColors.strikeRed),
            _statRow('ACCURACY',
                '${state.accuracy.toStringAsFixed(1)}%', CipherColors.accentGreen),
            _statRow('DATA FRAGMENTS',
                '+${state.dataFragments}', CipherColors.accentCyan),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                _overlayButton('[ RETRY ]', accent, onRetry),
                const SizedBox(width: 16),
                _overlayButton('[ HUB ]', CipherColors.textSecondary, onExit),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statRow(String label, String value, Color color) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 180,
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 11,
                  color: CipherColors.textSecondary,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      );

  Widget _overlayButton(String label, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 1.5),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 2,
            ),
          ),
        ),
      );
}
