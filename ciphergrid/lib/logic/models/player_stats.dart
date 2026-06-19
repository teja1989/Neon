/// Persistent player statistics and profile — no codegen needed.
/// Stored and loaded via SharedPreferences directly.
final class PlayerStats {
  const PlayerStats({
    required this.hackerHandle,
    required this.gamesPlayed,
    required this.gamesWon,
    required this.stealthWins,
    required this.escapeWins,
    required this.signalInterceptWins,
    required this.totalDataFragments,
    required this.currentStreak,
    required this.longestStreak,
    required this.bestStealthSeconds,
    required this.totalSignalsGuided,
  });

  factory PlayerStats.initial() => PlayerStats(
        hackerHandle: _generateHandle(),
        gamesPlayed: 0,
        gamesWon: 0,
        stealthWins: 0,
        escapeWins: 0,
        signalInterceptWins: 0,
        totalDataFragments: 0,
        currentStreak: 0,
        longestStreak: 0,
        bestStealthSeconds: 0,
        totalSignalsGuided: 0,
      );

  factory PlayerStats.fromMap(Map<String, Object> m) => PlayerStats(
        hackerHandle: m['handle'] as String? ?? _generateHandle(),
        gamesPlayed: m['games_played'] as int? ?? 0,
        gamesWon: m['games_won'] as int? ?? 0,
        stealthWins: m['stealth_wins'] as int? ?? 0,
        escapeWins: m['escape_wins'] as int? ?? 0,
        signalInterceptWins: m['signal_wins'] as int? ?? 0,
        totalDataFragments: m['data_fragments'] as int? ?? 0,
        currentStreak: m['current_streak'] as int? ?? 0,
        longestStreak: m['longest_streak'] as int? ?? 0,
        bestStealthSeconds: m['best_stealth_s'] as int? ?? 0,
        totalSignalsGuided: m['signals_guided'] as int? ?? 0,
      );

  final String hackerHandle;
  final int gamesPlayed;
  final int gamesWon;
  final int stealthWins;
  final int escapeWins;
  final int signalInterceptWins;
  final int totalDataFragments;
  final int currentStreak;
  final int longestStreak;
  final int bestStealthSeconds;
  final int totalSignalsGuided;

  double get winRate =>
      gamesPlayed == 0 ? 0.0 : (gamesWon / gamesPlayed) * 100;

  int get playerLevel => (totalDataFragments ~/ 500).clamp(1, 99);

  String get rankTitle {
    final int lvl = playerLevel;
    if (lvl >= 50) return 'PHANTOM';
    if (lvl >= 30) return 'WRAITH';
    if (lvl >= 20) return 'SPECTER';
    if (lvl >= 10) return 'GHOST';
    if (lvl >= 5) return 'SHADOW';
    return 'RECRUIT';
  }

  Map<String, Object> toMap() => <String, Object>{
        'handle': hackerHandle,
        'games_played': gamesPlayed,
        'games_won': gamesWon,
        'stealth_wins': stealthWins,
        'escape_wins': escapeWins,
        'signal_wins': signalInterceptWins,
        'data_fragments': totalDataFragments,
        'current_streak': currentStreak,
        'longest_streak': longestStreak,
        'best_stealth_s': bestStealthSeconds,
        'signals_guided': totalSignalsGuided,
      };

  PlayerStats copyWith({
    String? hackerHandle,
    int? gamesPlayed,
    int? gamesWon,
    int? stealthWins,
    int? escapeWins,
    int? signalInterceptWins,
    int? totalDataFragments,
    int? currentStreak,
    int? longestStreak,
    int? bestStealthSeconds,
    int? totalSignalsGuided,
  }) =>
      PlayerStats(
        hackerHandle: hackerHandle ?? this.hackerHandle,
        gamesPlayed: gamesPlayed ?? this.gamesPlayed,
        gamesWon: gamesWon ?? this.gamesWon,
        stealthWins: stealthWins ?? this.stealthWins,
        escapeWins: escapeWins ?? this.escapeWins,
        signalInterceptWins: signalInterceptWins ?? this.signalInterceptWins,
        totalDataFragments: totalDataFragments ?? this.totalDataFragments,
        currentStreak: currentStreak ?? this.currentStreak,
        longestStreak: longestStreak ?? this.longestStreak,
        bestStealthSeconds: bestStealthSeconds ?? this.bestStealthSeconds,
        totalSignalsGuided: totalSignalsGuided ?? this.totalSignalsGuided,
      );

  static String _generateHandle() {
    const List<String> prefix = <String>[
      'NULL', 'ZERO', 'ECHO', 'NOVA', 'FLUX',
      'VOID', 'APEX', 'BYTE', 'CORE', 'DARK',
    ];
    const List<String> suffix = <String>[
      'X', 'PRIME', 'NEO', 'V2', 'OPS',
      'IO', 'SYS', 'NET', 'HEX', 'RIG',
    ];
    final int idx = DateTime.now().millisecondsSinceEpoch % prefix.length;
    final int sfx = (DateTime.now().microsecondsSinceEpoch ~/ 7) % suffix.length;
    final int num = DateTime.now().millisecondsSinceEpoch % 9000 + 1000;
    return '${prefix[idx]}_${suffix[sfx]}_$num';
  }
}
