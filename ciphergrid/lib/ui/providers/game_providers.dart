import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants.dart';
import '../../core/game_mode.dart';
import '../../logic/models/game_state.dart';
import '../../logic/sudoku_engine.dart';
import '../../logic/sudoku_validator.dart';

// ──────────────────────────────────────────────────────────────────────────────
// Data Fragments (currency) provider
// ──────────────────────────────────────────────────────────────────────────────

final AsyncNotifierProvider<DataFragmentsNotifier, int> dataFragmentsProvider =
    AsyncNotifierProvider<DataFragmentsNotifier, int>(
  DataFragmentsNotifier.new,
);

final class DataFragmentsNotifier extends AsyncNotifier<int> {
  static const String _key = 'data_fragments';

  @override
  Future<int> build() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_key) ?? 0;
  }

  Future<void> addFragments(int amount) async {
    final AsyncValue<int> current = state;
    final int currentVal = switch (current) {
      AsyncData<int>(:final int value) => value,
      _ => 0,
    };
    final int updated = currentVal + amount;
    state = AsyncData<int>(updated);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, updated);
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Game state provider
// ──────────────────────────────────────────────────────────────────────────────

final NotifierProvider<GameStateNotifier, GameState> gameStateProvider =
    NotifierProvider<GameStateNotifier, GameState>(GameStateNotifier.new);

final class GameStateNotifier extends Notifier<GameState> {
  static const String _activeBoardKey = 'active_board';
  static const String _solvedBoardKey = 'solved_board';
  static const String _isGivenKey = 'is_given';
  static const String _timerKey = 'timer_seconds';
  static const String _mistakesKey = 'mistake_count';
  static const String _modeKey = 'game_mode';

  final SudokuEngine _engine = SudokuEngine();
  Timer? _timer;

  @override
  GameState build() {
    // Attempt to restore persisted state on startup
    return _loadPersistedState() ?? GameState.idle();
  }

  /// Starts a fresh game in the given [mode].
  void startGame(GameMode mode) {
    _timer?.cancel();

    final int blanks = mode == GameMode.stealth
        ? CipherConstants.blanksStealth
        : CipherConstants.blanksEscape;

    final List<List<int>> solved = _engine.generateSolved();
    final List<List<int>> puzzle = _engine.generatePuzzle(blanks);
    final List<List<bool>> isGiven = _buildIsGivenMask(puzzle);

    final int initialTimer = mode == GameMode.escape
        ? CipherConstants.escapeModeSeconds
        : 0;

    state = GameState(
      activeBoard: puzzle,
      solvedBoard: solved,
      isGiven: isGiven,
      selectedIndex: null,
      timerSeconds: initialTimer,
      mistakeCount: 0,
      mode: mode,
      isLocked: false,
      isWon: false,
    );

    _persistState();
    _startTimer();
  }

  /// Selects a cell by index. Deselects if already selected.
  void selectCell(int? index) {
    state = state.copyWith(selectedIndex: index);
  }

  /// Places a digit [num] in the currently selected cell.
  void placeDigit(int num) {
    final int? idx = state.selectedIndex;
    if (idx == null || state.isLocked || state.isWon) return;

    final int row = idx ~/ 9;
    final int col = idx % 9;
    if (state.isGiven[row][col]) return;

    // Clone the active board
    final List<List<int>> newBoard = state.activeBoard
        .map((List<int> r) => List<int>.of(r))
        .toList();
    newBoard[row][col] = num;

    final int correct = state.solvedBoard[row][col];
    final bool isWrong = num != correct;

    int newMistakes = state.mistakeCount;
    bool isLocked = false;

    if (isWrong) {
      newMistakes++;
      if (state.mode == GameMode.stealth &&
          newMistakes >= CipherConstants.maxStrikes) {
        isLocked = true;
        _timer?.cancel();
      } else if (state.mode == GameMode.escape) {
        // In Escape mode: one wrong answer = immediate lockdown
        isLocked = true;
        _timer?.cancel();
      }
    }

    final bool isWon = !isWrong && SudokuValidator.isBoardComplete(newBoard);
    if (isWon) {
      _timer?.cancel();
      // Award data fragments
      ref.read(dataFragmentsProvider.notifier).addFragments(
            CipherConstants.dataFragmentsPerWin,
          );
    }

    state = state.copyWith(
      activeBoard: newBoard,
      mistakeCount: newMistakes,
      isLocked: isLocked,
      isWon: isWon,
    );

    _persistState();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.isLocked || state.isWon) {
        _timer?.cancel();
        return;
      }

      if (state.mode == GameMode.stealth) {
        // Count up
        state = state.copyWith(timerSeconds: state.timerSeconds + 1);
      } else {
        // Count down
        final int remaining = state.timerSeconds - 1;
        if (remaining <= 0) {
          state = state.copyWith(timerSeconds: 0, isLocked: true);
          _timer?.cancel();
        } else {
          state = state.copyWith(timerSeconds: remaining);
        }
      }
      _persistState();
    });
  }

  List<List<bool>> _buildIsGivenMask(List<List<int>> puzzle) {
    return puzzle
        .map(
          (List<int> row) => row.map((int v) => v != 0).toList(),
        )
        .toList();
  }

  // ── Persistence ──────────────────────────────────────────────

  void _persistState() {
    // Fire-and-forget: persist async without blocking game loop
    // ignore: unawaited_futures
    _persistStateAsync();
  }

  Future<void> _persistStateAsync() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final GameState s = state;
    await prefs.setString(_activeBoardKey, _boardToString(s.activeBoard));
    await prefs.setString(_solvedBoardKey, _boardToString(s.solvedBoard));
    await prefs.setString(_isGivenKey, _maskToString(s.isGiven));
    await prefs.setInt(_timerKey, s.timerSeconds);
    await prefs.setInt(_mistakesKey, s.mistakeCount);
    await prefs.setString(_modeKey, s.mode.name);
  }

  GameState? _loadPersistedState() {
    // Sync loading not possible — return null and rely on AsyncNotifier startup
    // In practice, initial state is idle and games are explicitly started.
    return null;
  }

  String _boardToString(List<List<int>> board) =>
      board.map((List<int> r) => r.join(',')).join(';');

  String _maskToString(List<List<bool>> mask) =>
      mask.map((List<bool> r) => r.map((bool v) => v ? '1' : '0').join(',')).join(';');
}
