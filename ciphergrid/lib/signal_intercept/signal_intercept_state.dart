/// Immutable state for the Signal Intercept mini-game.
final class SignalInterceptState {
  const SignalInterceptState({
    required this.signalsGuided,
    required this.signalsMissed,
    required this.strikes,
    required this.dataFragments,
    required this.elapsedSeconds,
    required this.spawnInterval,
    required this.entityVelocity,
    required this.isActive,
    required this.isGameOver,
    required this.isWon,
    required this.difficultyLevel,
  });

  factory SignalInterceptState.initial() => const SignalInterceptState(
        signalsGuided: 0,
        signalsMissed: 0,
        strikes: 0,
        dataFragments: 0,
        elapsedSeconds: 0,
        spawnInterval: 3.0,
        entityVelocity: 60.0,
        isActive: false,
        isGameOver: false,
        isWon: false,
        difficultyLevel: 1,
      );

  final int signalsGuided;
  final int signalsMissed;
  final int strikes;
  final int dataFragments;
  final int elapsedSeconds;
  final double spawnInterval;   // seconds between spawns
  final double entityVelocity;  // px per second
  final bool isActive;
  final bool isGameOver;
  final bool isWon;
  final int difficultyLevel;

  static const int maxStrikes = 5;
  static const int winTarget = 20;         // guide 20 signals to win
  static const int fragmentsPerSignal = 25;

  double get accuracy => signalsGuided + signalsMissed == 0
      ? 0.0
      : signalsGuided / (signalsGuided + signalsMissed) * 100;

  SignalInterceptState copyWith({
    int? signalsGuided,
    int? signalsMissed,
    int? strikes,
    int? dataFragments,
    int? elapsedSeconds,
    double? spawnInterval,
    double? entityVelocity,
    bool? isActive,
    bool? isGameOver,
    bool? isWon,
    int? difficultyLevel,
  }) =>
      SignalInterceptState(
        signalsGuided: signalsGuided ?? this.signalsGuided,
        signalsMissed: signalsMissed ?? this.signalsMissed,
        strikes: strikes ?? this.strikes,
        dataFragments: dataFragments ?? this.dataFragments,
        elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
        spawnInterval: spawnInterval ?? this.spawnInterval,
        entityVelocity: entityVelocity ?? this.entityVelocity,
        isActive: isActive ?? this.isActive,
        isGameOver: isGameOver ?? this.isGameOver,
        isWon: isWon ?? this.isWon,
        difficultyLevel: difficultyLevel ?? this.difficultyLevel,
      );
}
