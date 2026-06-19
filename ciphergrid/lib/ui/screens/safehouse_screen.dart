import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/game_mode.dart';
import '../providers/game_providers.dart';
import 'game_screen.dart';

/// The Safehouse — cyberpunk main menu terminal screen.
final class SafehouseScreen extends ConsumerWidget {
  const SafehouseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<int> fragments = ref.watch(dataFragmentsProvider);
    final int fragmentCount = switch (fragments) {
      AsyncData<int>(:final int value) => value,
      _ => 0,
    };

    return Scaffold(
      backgroundColor: CipherColors.bgDeep,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            // Scanline overlay effect
            const _ScanlineOverlay(),
            // Main content
            Column(
              children: <Widget>[
                const SizedBox(height: 48),
                _buildHeader(),
                const SizedBox(height: 8),
                _buildSubtitle(),
                const SizedBox(height: 48),
                _buildDataFragmentsDisplay(fragmentCount),
                const Spacer(),
                _buildMenuButtons(context, ref),
                const Spacer(),
                _buildFooter(),
                const SizedBox(height: 32),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: <Widget>[
        // Glowing title
        ShaderMask(
          shaderCallback: (Rect bounds) => const LinearGradient(
            colors: <Color>[CipherColors.accentGreen, CipherColors.accentCyan],
          ).createShader(bounds),
          child: const Text(
            'CIPHER\nGRID',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 52,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.0,
              letterSpacing: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubtitle() {
    return const Text(
      '// SUDOKU.INFILTRATION.PROTOCOL.v2.1',
      style: TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 11,
        color: CipherColors.textSecondary,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildDataFragmentsDisplay(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: CipherColors.accentCyan.withAlpha(80)),
        color: CipherColors.accentCyan.withAlpha(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.memory,
            color: CipherColors.accentCyan,
            size: 16,
          ),
          const SizedBox(width: 12),
          Text(
            'DATA FRAGMENTS: ${count.toString().padLeft(6, '0')}',
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 13,
              color: CipherColors.accentCyan,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuButtons(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: <Widget>[
          // ── STEALTH MODE ─────────────────────────────────────
          _CipherButton(
            id: 'btn_stealth_mode',
            label: '[ STEALTH MODE ]',
            sublabel: '3 STRIKES · NO TIMER · INFILTRATE QUIETLY',
            accentColor: CipherColors.accentGreen,
            onPressed: () {
              ref.read(gameStateProvider.notifier).startGame(GameMode.stealth);
              Navigator.of(context).push(
                _glitchRoute(const GameScreen()),
              );
            },
          ),
          const SizedBox(height: 16),
          // ── ESCAPE MODE ──────────────────────────────────────
          _CipherButton(
            id: 'btn_escape_mode',
            label: '[ ESCAPE MODE ]',
            sublabel: '10:00 COUNTDOWN · ONE WRONG MOVE ENDS IT',
            accentColor: CipherColors.accentCyan,
            onPressed: () {
              ref.read(gameStateProvider.notifier).startGame(GameMode.escape);
              Navigator.of(context).push(
                _glitchRoute(const GameScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return const Text(
      'MAINFRAMES BREACHED: SEE DOSSIER  //  BUILD 2026.1',
      style: TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 9,
        color: CipherColors.textSecondary,
        letterSpacing: 1.5,
      ),
    );
  }

  Route<void> _glitchRoute(Widget page) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, Animation<double> animation, __, Widget child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          ),
          child: child,
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Private widgets
// ──────────────────────────────────────────────────────────────────────────────

final class _CipherButton extends StatelessWidget {
  const _CipherButton({
    required this.id,
    required this.label,
    required this.sublabel,
    required this.accentColor,
    required this.onPressed,
  });

  final String id;
  final String label;
  final String sublabel;
  final Color accentColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey<String>(id),
        onTap: onPressed,
        borderRadius: BorderRadius.zero,
        hoverColor: accentColor.withAlpha(20),
        splashColor: accentColor.withAlpha(40),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
          decoration: BoxDecoration(
            border: Border.all(color: accentColor, width: 1.5),
            color: accentColor.withAlpha(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                sublabel,
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  color: accentColor.withAlpha(140),
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Subtle scanline overlay for CRT monitor aesthetic.
final class _ScanlineOverlay extends StatelessWidget {
  const _ScanlineOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _ScanlinePainter(),
        ),
      ),
    );
  }
}

final class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.black.withAlpha(25)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
