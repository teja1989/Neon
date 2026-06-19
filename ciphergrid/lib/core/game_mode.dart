/// Enum representing the two available game modes in CipherGrid.
enum GameMode {
  /// No timer. Player gets exactly 3 strikes before SYSTEM LOCKDOWN.
  stealth,

  /// Strict countdown timer. A single wrong answer ends the run.
  escape,
}
