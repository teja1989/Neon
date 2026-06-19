import 'dart:math' as math;

import 'package:flame/game.dart' hide Route;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants.dart';
import '../../core/game_mode.dart';
import '../../logic/models/player_stats.dart';
import '../../signal_intercept/signal_intercept_screen.dart';
import '../hub_background_game.dart';
import '../providers/game_providers.dart';
import '../providers/player_stats_provider.dart';
import 'game_screen.dart';

/// Premium cyberpunk Hub — player profile, analytics dashboard,
/// multi-game launcher, achievements, and recent activity log.
final class HubScreen extends ConsumerWidget {
  const HubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PlayerStats stats = ref.watch(playerStatsProvider);
    final double w = MediaQuery.sizeOf(context).width;
    final bool isWide = w > 800;

    return Scaffold(
      backgroundColor: CipherColors.bgDeep,
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: IgnorePointer(
              child: GameWidget<HubBackgroundGame>(game: HubBackgroundGame()),
            ),
          ),
          const _ScanlineOverlay(),
          SafeArea(
            child: isWide
                ? _WideLayout(stats: stats)
                : _NarrowLayout(stats: stats),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Wide layout (web / tablet)
// ─────────────────────────────────────────────────────────────────────────────

final class _WideLayout extends StatelessWidget {
  const _WideLayout({required this.stats});
  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Left panel
        SizedBox(
          width: 280,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: <Widget>[
                _PlayerIdentityCard(stats: stats),
                const SizedBox(height: 16),
                _AchievementsPanel(stats: stats),
              ],
            ),
          ),
        ),
        // Divider
        Container(width: 1, color: CipherColors.borderCell),
        // Right panel
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _TerminalHeader(),
                const SizedBox(height: 20),
                _MetricsDashboard(stats: stats),
                const SizedBox(height: 28),
                _SectionLabel('// SELECT OPERATION'),
                const SizedBox(height: 12),
                _GameSelectionRow(stats: stats),
                const SizedBox(height: 28),
                _SectionLabel('// RECENT ACTIVITY LOG'),
                const SizedBox(height: 12),
                _ActivityLog(stats: stats),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Narrow layout (mobile)
// ─────────────────────────────────────────────────────────────────────────────

final class _NarrowLayout extends StatelessWidget {
  const _NarrowLayout({required this.stats});
  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _TerminalHeader(),
          const SizedBox(height: 16),
          _PlayerIdentityCard(stats: stats),
          const SizedBox(height: 16),
          _MetricsDashboard(stats: stats),
          const SizedBox(height: 24),
          _SectionLabel('// SELECT OPERATION'),
          const SizedBox(height: 12),
          _GameSelectionColumn(stats: stats),
          const SizedBox(height: 24),
          _SectionLabel('// ACHIEVEMENTS'),
          const SizedBox(height: 12),
          _AchievementsPanel(stats: stats),
          const SizedBox(height: 24),
          _SectionLabel('// ACTIVITY LOG'),
          const SizedBox(height: 12),
          _ActivityLog(stats: stats),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Terminal header
// ─────────────────────────────────────────────────────────────────────────────

final class _TerminalHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ShaderMask(
          shaderCallback: (Rect b) => const LinearGradient(
            colors: <Color>[CipherColors.accentGreen, CipherColors.accentCyan],
            stops: <double>[0.3, 1.0],
          ).createShader(b),
          child: Text(
            'CIPHERGRID',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 38,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 10,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '> OPERATIONS HUB  //  NEURAL_NET.v2.1  //  ${_timestamp()}',
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: CipherColors.textSecondary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(height: 1, color: CipherColors.accentGreen.withAlpha(60)),
      ],
    );
  }

  String _timestamp() {
    final DateTime n = DateTime.now();
    return '${n.year}.${n.month.toString().padLeft(2, '0')}.${n.day.toString().padLeft(2, '0')}';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Player identity card
// ─────────────────────────────────────────────────────────────────────────────

final class _PlayerIdentityCard extends StatelessWidget {
  const _PlayerIdentityCard({required this.stats});
  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: CipherColors.accentGreen.withAlpha(80)),
        color: CipherColors.accentGreen.withAlpha(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              // Avatar hexagon
              _HexAvatar(level: stats.playerLevel),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      stats.hackerHandle,
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: CipherColors.accentGreen,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stats.rankTitle,
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 10,
                        color: CipherColors.accentCyan,
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
              ),
              // Level badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: CipherColors.accentCyan, width: 1),
                ),
                child: Text(
                  'LVL ${stats.playerLevel.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: CipherColors.accentCyan,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // XP progress bar
          _XpBar(
            current: stats.totalDataFragments % 500,
            max: 500,
          ),
          const SizedBox(height: 4),
          Text(
            '${stats.totalDataFragments % 500} / 500 XP to next level',
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: CipherColors.textSecondary,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

final class _HexAvatar extends StatelessWidget {
  const _HexAvatar({required this.level});
  final int level;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(52, 52),
      painter: _HexPainter(level: level),
    );
  }
}

final class _HexPainter extends CustomPainter {
  const _HexPainter({required this.level});
  final int level;

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double r = cx - 2;

    final Path hex = Path();
    for (int i = 0; i < 6; i++) {
      final double angle = (i * 60 - 30) * math.pi / 180;
      final double x = cx + r * math.cos(angle);
      final double y = cy + r * math.sin(angle);
      i == 0 ? hex.moveTo(x, y) : hex.lineTo(x, y);
    }
    hex.close();

    canvas.drawPath(
      hex,
      Paint()..color = CipherColors.accentGreen.withAlpha(20),
    );
    canvas.drawPath(
      hex,
      Paint()
        ..color = CipherColors.accentGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: level.toString().padLeft(2, '0'),
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: CipherColors.accentGreen,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(cx - tp.width / 2, cy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

final class _XpBar extends StatelessWidget {
  const _XpBar({required this.current, required this.max});
  final int current;
  final int max;

  @override
  Widget build(BuildContext context) {
    final double pct = max == 0 ? 0 : (current / max).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (_, BoxConstraints c) => Stack(
        children: <Widget>[
          Container(
            height: 4,
            width: c.maxWidth,
            color: CipherColors.accentGreen.withAlpha(25),
          ),
          Container(
            height: 4,
            width: c.maxWidth * pct,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  CipherColors.accentGreen,
                  CipherColors.accentCyan,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Metrics dashboard — 6 stat cards
// ─────────────────────────────────────────────────────────────────────────────

final class _MetricsDashboard extends StatelessWidget {
  const _MetricsDashboard({required this.stats});
  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    final String bestTime = stats.bestStealthSeconds == 0
        ? '--:--'
        : '${(stats.bestStealthSeconds ~/ 60).toString().padLeft(2, '0')}:${(stats.bestStealthSeconds % 60).toString().padLeft(2, '0')}';

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        _MetricCard(
          label: 'TOTAL OPS',
          value: stats.gamesPlayed.toString().padLeft(4, '0'),
          icon: Icons.terminal,
          color: CipherColors.accentGreen,
        ),
        _MetricCard(
          label: 'WIN RATE',
          value: '${stats.winRate.toStringAsFixed(1)}%',
          icon: Icons.trending_up,
          color: CipherColors.accentCyan,
        ),
        _MetricCard(
          label: 'DATA FRAGS',
          value: stats.totalDataFragments.toString().padLeft(5, '0'),
          icon: Icons.memory,
          color: CipherColors.accentCyan,
        ),
        _MetricCard(
          label: 'STREAK',
          value: '×${stats.currentStreak}',
          icon: Icons.bolt,
          color:
              stats.currentStreak > 0 ? CipherColors.accentGreen : CipherColors.textSecondary,
        ),
        _MetricCard(
          label: 'BEST TIME',
          value: bestTime,
          icon: Icons.timer_outlined,
          color: CipherColors.accentGreen,
        ),
        _MetricCard(
          label: 'SIGNALS',
          value: stats.totalSignalsGuided.toString().padLeft(4, '0'),
          icon: Icons.radar,
          color: CipherColors.accentCyan,
        ),
      ],
    );
  }
}

final class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: color.withAlpha(80), width: 1),
        color: color.withAlpha(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, color: color.withAlpha(150), size: 12),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  color: color.withAlpha(150),
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Game selection
// ─────────────────────────────────────────────────────────────────────────────

final class _GameSelectionRow extends ConsumerWidget {
  const _GameSelectionRow({required this.stats});
  final PlayerStats stats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: <Widget>[
        Expanded(child: _CipherSudokuCard(stats: stats, ref: ref)),
        const SizedBox(width: 12),
        Expanded(child: _SignalInterceptCard(stats: stats)),
        const SizedBox(width: 12),
        Expanded(child: _LockedGameCard(title: 'NEURAL NET', comingSoon: true)),
      ],
    );
  }
}

final class _GameSelectionColumn extends ConsumerWidget {
  const _GameSelectionColumn({required this.stats});
  final PlayerStats stats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: <Widget>[
        _CipherSudokuCard(stats: stats, ref: ref),
        const SizedBox(height: 10),
        _SignalInterceptCard(stats: stats),
        const SizedBox(height: 10),
        _LockedGameCard(title: 'NEURAL NET', comingSoon: true),
      ],
    );
  }
}

final class _CipherSudokuCard extends ConsumerWidget {
  const _CipherSudokuCard({required this.stats, required this.ref});
  final PlayerStats stats;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef r) {
    return _GameCard(
      title: 'CIPHER\nSUDOKU',
      subtitle: 'MATRIX INFILTRATION',
      description:
          'Break encrypted number grids. Choose Stealth (3 strikes) or Escape (time trial) protocols.',
      accentColor: CipherColors.accentGreen,
      statLabel1: 'BREACHES',
      statValue1: '${stats.stealthWins + stats.escapeWins}',
      statLabel2: 'WIN RATE',
      statValue2: '${stats.winRate.toStringAsFixed(0)}%',
      icon: Icons.grid_4x4,
      onStealth: () {
        ref.read(gameStateProvider.notifier).startGame(GameMode.stealth);
        Navigator.of(context).push(_fadeRoute(const GameScreen()));
      },
      onEscape: () {
        ref.read(gameStateProvider.notifier).startGame(GameMode.escape);
        Navigator.of(context).push(_fadeRoute(const GameScreen()));
      },
    );
  }

  Route<void> _fadeRoute(Widget page) => PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, Animation<double> a, __, Widget child) =>
            FadeTransition(
          opacity: CurvedAnimation(parent: a, curve: Curves.easeInOut),
          child: child,
        ),
      );
}

final class _SignalInterceptCard extends StatelessWidget {
  const _SignalInterceptCard({required this.stats});
  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    return _GameCard(
      title: 'SIGNAL\nINTERCEPT',
      subtitle: 'ATC VECTOR PROTOCOL',
      description:
          'Guide incoming Data Transport signals to runway lanes. Draw paths before they breach the core.',
      accentColor: CipherColors.accentCyan,
      statLabel1: 'GUIDED',
      statValue1: '${stats.totalSignalsGuided}',
      statLabel2: 'WINS',
      statValue2: '${stats.signalInterceptWins}',
      icon: Icons.radar,
      onStealth: () {
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 400),
            pageBuilder: (_, __, ___) => const SignalInterceptScreen(),
            transitionsBuilder: (_, Animation<double> a, __, Widget child) =>
                FadeTransition(
              opacity: CurvedAnimation(parent: a, curve: Curves.easeInOut),
              child: child,
            ),
          ),
        );
      },
      primaryButtonLabel: '[ INTERCEPT ]',
    );
  }
}

final class _LockedGameCard extends StatelessWidget {
  const _LockedGameCard({
    required this.title,
    this.comingSoon = false,
  });
  final String title;
  final bool comingSoon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(
            color: CipherColors.textSecondary.withAlpha(40), width: 1),
        color: CipherColors.textSecondary.withAlpha(5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.lock_outline,
              color: CipherColors.textSecondary.withAlpha(80), size: 28),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: CipherColors.textSecondary.withAlpha(80),
              letterSpacing: 2,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          if (comingSoon)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(
                    color: CipherColors.textSecondary.withAlpha(60)),
              ),
              child: const Text(
                'COMING SOON',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  color: CipherColors.textSecondary,
                  letterSpacing: 2,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

final class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.accentColor,
    required this.statLabel1,
    required this.statValue1,
    required this.statLabel2,
    required this.statValue2,
    required this.icon,
    this.onStealth,
    this.onEscape,
    this.primaryButtonLabel,
  });

  final String title;
  final String subtitle;
  final String description;
  final Color accentColor;
  final String statLabel1;
  final String statValue1;
  final String statLabel2;
  final String statValue2;
  final IconData icon;
  final VoidCallback? onStealth;
  final VoidCallback? onEscape;
  final String? primaryButtonLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: accentColor.withAlpha(120), width: 1.5),
        color: accentColor.withAlpha(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, color: accentColor, size: 20),
              const Spacer(),
              Text(
                subtitle,
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 8,
                  color: accentColor.withAlpha(140),
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: accentColor,
              letterSpacing: 2,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: CipherColors.textSecondary,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          // Mini stats
          Row(
            children: <Widget>[
              _miniStat(statLabel1, statValue1, accentColor),
              const SizedBox(width: 16),
              _miniStat(statLabel2, statValue2, accentColor),
            ],
          ),
          const SizedBox(height: 16),
          // Action buttons
          if (onEscape != null)
            Row(
              children: <Widget>[
                Expanded(
                  child: _ActionButton(
                    label: '[ STEALTH ]',
                    color: accentColor,
                    onTap: onStealth!,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ActionButton(
                    label: '[ ESCAPE ]',
                    color: accentColor,
                    onTap: onEscape!,
                    outlined: true,
                  ),
                ),
              ],
            )
          else if (onStealth != null)
            _ActionButton(
              label: primaryButtonLabel ?? '[ LAUNCH ]',
              color: accentColor,
              onTap: onStealth!,
              fullWidth: true,
            ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value, Color color) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 18,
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

final class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.color,
    required this.onTap,
    this.outlined = false,
    this.fullWidth = false,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool outlined;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: color.withAlpha(40),
        hoverColor: color.withAlpha(20),
        child: Container(
          width: fullWidth ? double.infinity : null,
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 1),
            color: outlined ? Colors.transparent : color.withAlpha(20),
          ),
          alignment: Alignment.center,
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
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Achievements panel
// ─────────────────────────────────────────────────────────────────────────────

final class _AchievementsPanel extends StatelessWidget {
  const _AchievementsPanel({required this.stats});
  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    final List<_Achievement> achievements = <_Achievement>[
      _Achievement(
        label: 'FIRST BREACH',
        icon: Icons.lock_open,
        unlocked: stats.gamesWon >= 1,
        description: 'Win your first game',
      ),
      _Achievement(
        label: 'GHOST',
        icon: Icons.visibility_off,
        unlocked: stats.stealthWins >= 5,
        description: '5 Stealth wins',
      ),
      _Achievement(
        label: 'ESCAPE ARTIST',
        icon: Icons.timer,
        unlocked: stats.escapeWins >= 5,
        description: '5 Escape wins',
      ),
      _Achievement(
        label: 'SIGNAL MASTER',
        icon: Icons.radar,
        unlocked: stats.signalInterceptWins >= 10,
        description: '10 Signal wins',
      ),
      _Achievement(
        label: 'DATA HOARDER',
        icon: Icons.storage,
        unlocked: stats.totalDataFragments >= 1000,
        description: '1000 Fragments',
      ),
      _Achievement(
        label: 'HOT STREAK',
        icon: Icons.bolt,
        unlocked: stats.longestStreak >= 5,
        description: '5-game win streak',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          '// ACHIEVEMENTS',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: CipherColors.textSecondary,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: achievements
              .map((final _Achievement a) => _AchievementBadge(achievement: a))
              .toList(),
        ),
      ],
    );
  }
}

final class _Achievement {
  const _Achievement({
    required this.label,
    required this.icon,
    required this.unlocked,
    required this.description,
  });
  final String label;
  final IconData icon;
  final bool unlocked;
  final String description;
}

final class _AchievementBadge extends StatelessWidget {
  const _AchievementBadge({required this.achievement});
  final _Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final Color color = achievement.unlocked
        ? CipherColors.accentGreen
        : CipherColors.textSecondary.withAlpha(50);

    return Tooltip(
      message: achievement.description,
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 1),
          color: achievement.unlocked
              ? CipherColors.accentGreen.withAlpha(15)
              : Colors.transparent,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(achievement.icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(
              achievement.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 7,
                color: color,
                letterSpacing: 0.5,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Activity log
// ─────────────────────────────────────────────────────────────────────────────

final class _ActivityLog extends StatelessWidget {
  const _ActivityLog({required this.stats});
  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    final List<String> entries = <String>[
      '> PROFILE LOADED  //  HANDLE: ${stats.hackerHandle}',
      '> TOTAL OPERATIONS: ${stats.gamesPlayed}  //  WINS: ${stats.gamesWon}',
      if (stats.stealthWins > 0)
        '> STEALTH INFILTRATIONS COMPLETED: ${stats.stealthWins}',
      if (stats.escapeWins > 0)
        '> ESCAPE PROTOCOLS EXECUTED: ${stats.escapeWins}',
      if (stats.totalSignalsGuided > 0)
        '> DATA TRANSPORTS GUIDED: ${stats.totalSignalsGuided}',
      if (stats.currentStreak > 0)
        '> ACTIVE STREAK: ×${stats.currentStreak}  //  PERSONAL BEST: ×${stats.longestStreak}',
      '> DATA FRAGMENTS COLLECTED: ${stats.totalDataFragments}',
      '> SYSTEM STATUS: ONLINE  //  NEURAL NET STABLE',
      '> AWAITING OPERATOR INPUT...',
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: CipherColors.borderCell),
        color: Colors.black.withAlpha(60),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: entries
            .map(
              (String e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  e,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: CipherColors.textSecondary,
                    height: 1.5,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers & decorations
// ─────────────────────────────────────────────────────────────────────────────

final class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 11,
          color: CipherColors.textSecondary,
          letterSpacing: 2,
        ),
      );
}

/// Subtle scanline overlay
final class _ScanlineOverlay extends StatelessWidget {
  const _ScanlineOverlay();

  @override
  Widget build(BuildContext context) => Positioned.fill(
        child: IgnorePointer(
          child: CustomPaint(painter: _ScanlinePainter()),
        ),
      );
}

final class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.black.withAlpha(20)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

