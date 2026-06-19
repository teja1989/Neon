import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/game_mode.dart';

part 'game_state.freezed.dart';

/// Immutable state model for a single CipherGrid game session.
/// Generated with Freezed for value equality and copyWith support.
@freezed
abstract class GameState with _$GameState {
  const factory GameState({
    /// The live board the player is interacting with (0 = empty cell).
    required List<List<int>> activeBoard,

    /// The fully solved reference board for validation.
    required List<List<int>> solvedBoard,

    /// Marks which cells were pre-filled (given) and cannot be edited.
    required List<List<bool>> isGiven,

    /// Currently selected cell index (row * 9 + col), or null.
    required int? selectedIndex,

    /// Elapsed time in seconds (counts up in Stealth; counts down in Escape).
    required int timerSeconds,

    /// Number of incorrect placements made by the player.
    required int mistakeCount,

    /// Active game mode.
    required GameMode mode,

    /// True when the player has triggered SYSTEM LOCKDOWN (3 strikes, or
    /// timer expired in Escape mode).
    @Default(false) bool isLocked,

    /// True when the player has successfully completed the board.
    @Default(false) bool isWon,
  }) = _GameState;

  /// Convenience factory for a blank/idle state before a game starts.
  factory GameState.idle() => const GameState(
        activeBoard: <List<int>>[],
        solvedBoard: <List<int>>[],
        isGiven: <List<bool>>[],
        selectedIndex: null,
        timerSeconds: 0,
        mistakeCount: 0,
        mode: GameMode.stealth,
      );
}
