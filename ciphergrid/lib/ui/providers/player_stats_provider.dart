import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../logic/models/player_stats.dart';

final NotifierProvider<PlayerStatsNotifier, PlayerStats> playerStatsProvider =
    NotifierProvider<PlayerStatsNotifier, PlayerStats>(
  PlayerStatsNotifier.new,
);

final class PlayerStatsNotifier extends Notifier<PlayerStats> {
  static const String _prefix = 'ps_';

  @override
  PlayerStats build() {
    // Boot with defaults; async load happens in initAsync
    _loadAsync();
    return PlayerStats.initial();
  }

  Future<void> _loadAsync() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, Object> saved = <String, Object>{};
    for (final String key in prefs.getKeys()) {
      if (key.startsWith(_prefix)) {
        final Object? v = prefs.get(key);
        if (v != null) saved[key.substring(_prefix.length)] = v;
      }
    }
    if (saved.isNotEmpty) {
      state = PlayerStats.fromMap(saved);
    }
  }

  Future<void> _save() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    for (final MapEntry<String, Object> e in state.toMap().entries) {
      final String k = '$_prefix${e.key}';
      final Object v = e.value;
      if (v is int) await prefs.setInt(k, v);
      if (v is String) await prefs.setString(k, v);
    }
  }

  /// Record a completed sudoku game result.
  void recordSudokuResult({
    required bool won,
    required bool isStealth,
    required int elapsedSeconds,
    required int dataFragmentsEarned,
  }) {
    final int newPlayed = state.gamesPlayed + 1;
    final int newWon = won ? state.gamesWon + 1 : state.gamesWon;
    final int newStealth =
        (won && isStealth) ? state.stealthWins + 1 : state.stealthWins;
    final int newEscape =
        (won && !isStealth) ? state.escapeWins + 1 : state.escapeWins;
    final int newStreak = won ? state.currentStreak + 1 : 0;
    final int newLongest =
        newStreak > state.longestStreak ? newStreak : state.longestStreak;
    int newBest = state.bestStealthSeconds;
    if (won && isStealth) {
      newBest = (state.bestStealthSeconds == 0 || elapsedSeconds < state.bestStealthSeconds)
          ? elapsedSeconds
          : state.bestStealthSeconds;
    }
    state = state.copyWith(
      gamesPlayed: newPlayed,
      gamesWon: newWon,
      stealthWins: newStealth,
      escapeWins: newEscape,
      currentStreak: newStreak,
      longestStreak: newLongest,
      bestStealthSeconds: newBest,
      totalDataFragments: state.totalDataFragments + dataFragmentsEarned,
    );
    // ignore: unawaited_futures
    _save();
  }

  /// Record a Signal Intercept game result.
  void recordSignalResult({
    required int signalsGuided,
    required int dataFragmentsEarned,
    required bool won,
  }) {
    final int newWins =
        won ? state.signalInterceptWins + 1 : state.signalInterceptWins;
    state = state.copyWith(
      gamesPlayed: state.gamesPlayed + 1,
      gamesWon: won ? state.gamesWon + 1 : state.gamesWon,
      signalInterceptWins: newWins,
      totalSignalsGuided: state.totalSignalsGuided + signalsGuided,
      totalDataFragments: state.totalDataFragments + dataFragmentsEarned,
      currentStreak: won ? state.currentStreak + 1 : 0,
      longestStreak: won
          ? (state.currentStreak + 1 > state.longestStreak
              ? state.currentStreak + 1
              : state.longestStreak)
          : state.longestStreak,
    );
    // ignore: unawaited_futures
    _save();
  }
}
