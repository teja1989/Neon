import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../game/bridge/game_bridge.dart';
import '../../game/cipher_grid_game.dart';
import '../../logic/models/game_state.dart';
import '../providers/game_providers.dart';
import '../widgets/hud_overlay.dart';

/// Game screen: embeds the Flame canvas via [GameWidget] with a Flutter HUD
/// overlay and number keypad for input.
final class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

final class _GameScreenState extends ConsumerState<GameScreen> {
  late final GameBridge _bridge;
  late final CipherGridGame _game;

  @override
  void initState() {
    super.initState();
    _bridge = GameBridge();
    _game = CipherGridGame(bridge: _bridge);

    // Listen to bridge cell taps and forward to Riverpod
    _bridge.tappedCell.addListener(() {
      final int? idx = _bridge.tappedCell.value;
      ref.read(gameStateProvider.notifier).selectCell(idx);
    });
  }

  @override
  void dispose() {
    _bridge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Sync Flame board whenever game state changes
    ref.listen<GameState>(gameStateProvider, (_, GameState next) {
      _game.updateBoard(next);
    });

    final GameState gameState = ref.watch(gameStateProvider);

    return Scaffold(
      backgroundColor: CipherColors.bgDeep,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // ── HUD bar ─────────────────────────────────────────────
            HudOverlay(gameState: gameState),
            // ── Flame canvas ─────────────────────────────────────────
            Expanded(
              child: Stack(
                children: <Widget>[
                  GameWidget<CipherGridGame>(game: _game),
                  // SYSTEM LOCKDOWN overlay
                  if (gameState.isLocked)
                    const _LockdownOverlay(),
                  if (gameState.isWon)
                    const _WinOverlay(),
                ],
              ),
            ),
            // ── Number keypad ────────────────────────────────────────
            if (!gameState.isLocked && !gameState.isWon)
              _NumberKeypad(
                onNumber: (int n) =>
                    ref.read(gameStateProvider.notifier).placeDigit(n),
              ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────

/// 9-key number pad rendered as Flutter widgets beneath the Flame canvas.
final class _NumberKeypad extends StatelessWidget {
  const _NumberKeypad({required this.onNumber});

  final void Function(int) onNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CipherColors.bgCharcoal,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: <Widget>[
          for (int n = 1; n <= 9; n++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: ValueKey<String>('keypad_$n'),
                    onTap: () => onNumber(n),
                    borderRadius: BorderRadius.zero,
                    splashColor: CipherColors.accentGreen.withAlpha(60),
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: CipherColors.borderCell,
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$n',
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: CipherColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Full-screen SYSTEM LOCKDOWN overlay.
final class _LockdownOverlay extends StatelessWidget {
  const _LockdownOverlay();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withAlpha(200),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text(
              '⚠ SYSTEM LOCKDOWN ⚠',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: CipherColors.strikeRed,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'ACCESS DENIED\nCONNECTION TO MAINFRAME LOST',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 13,
                color: CipherColors.textSecondary,
                letterSpacing: 2,
                height: 1.8,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              key: const ValueKey<String>('btn_return_to_safehouse'),
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: CipherColors.strikeRed,
                side: const BorderSide(color: CipherColors.strikeRed),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: const Text(
                '[ RETURN TO SAFEHOUSE ]',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen WIN state overlay.
final class _WinOverlay extends StatelessWidget {
  const _WinOverlay();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withAlpha(180),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ShaderMask(
              shaderCallback: (Rect bounds) => const LinearGradient(
                colors: <Color>[
                  CipherColors.accentGreen,
                  CipherColors.accentCyan,
                ],
              ).createShader(bounds),
              child: const Text(
                '✓ MAINFRAME BREACHED',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 3,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '+${CipherConstants.dataFragmentsPerWin} DATA FRAGMENTS ACQUIRED',
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 13,
                color: CipherColors.accentCyan,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              key: const ValueKey<String>('btn_win_return'),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('[ RETURN TO SAFEHOUSE ]'),
            ),
          ],
        ),
      ),
    );
  }
}
