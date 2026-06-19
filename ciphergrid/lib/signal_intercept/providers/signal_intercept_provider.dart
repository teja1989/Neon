import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../signal_intercept_state.dart';

final NotifierProvider<SignalInterceptNotifier, SignalInterceptState>
    signalInterceptProvider =
    NotifierProvider<SignalInterceptNotifier, SignalInterceptState>(
  SignalInterceptNotifier.new,
);

final class SignalInterceptNotifier extends Notifier<SignalInterceptState> {
  @override
  SignalInterceptState build() => SignalInterceptState.initial();

  void startGame() {
    state = SignalInterceptState.initial().copyWith(isActive: true);
  }

  void reset() {
    state = SignalInterceptState.initial();
  }

  /// Called by the Flame game every second via a timer in the game loop.
  void tickSecond() {
    if (!state.isActive || state.isGameOver) return;
    final int newElapsed = state.elapsedSeconds + 1;

    // Scale difficulty every 30 seconds
    SignalInterceptState updated = state.copyWith(elapsedSeconds: newElapsed);
    if (newElapsed > 0 && newElapsed % 30 == 0) {
      final int newLevel = state.difficultyLevel + 1;
      final double newInterval =
          (state.spawnInterval * 0.85).clamp(0.6, double.infinity);
      final double newVelocity = state.entityVelocity * 1.10;
      updated = updated.copyWith(
        difficultyLevel: newLevel,
        spawnInterval: newInterval,
        entityVelocity: newVelocity,
      );
    }
    state = updated;
  }

  /// Called when a DataTransport successfully reaches a runway lane.
  void onSignalGuided() {
    if (!state.isActive) return;
    final int newGuided = state.signalsGuided + 1;
    final int newFragments =
        state.dataFragments + SignalInterceptState.fragmentsPerSignal;
    final bool won = newGuided >= SignalInterceptState.winTarget;
    state = state.copyWith(
      signalsGuided: newGuided,
      dataFragments: newFragments,
      isWon: won,
      isGameOver: won,
      isActive: !won,
    );
  }

  /// Called when a DataTransport reaches center without guidance (missed).
  void onSignalMissed() {
    if (!state.isActive) return;
    final int newMissed = state.signalsMissed + 1;
    final int newStrikes = state.strikes + 1;
    final bool over = newStrikes >= SignalInterceptState.maxStrikes;
    state = state.copyWith(
      signalsMissed: newMissed,
      strikes: newStrikes,
      isGameOver: over,
      isActive: !over,
      isWon: false,
    );
  }
}
