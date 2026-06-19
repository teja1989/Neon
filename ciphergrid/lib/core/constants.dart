import 'package:flutter/material.dart';

/// Core color palette for CipherGrid's cyberpunk aesthetic.
/// All colors are strictly typed constants — no dynamic values.
abstract final class CipherColors {
  /// Primary backgrounds
  static const Color bgDeep = Color(0xFF0A0E17);
  static const Color bgCharcoal = Color(0xFF121212);
  static const Color bgCell = Color(0xFF0D1117);
  static const Color bgCellGiven = Color(0xFF141A24);
  static const Color bgBox = Color(0xFF0F1419);

  /// Neon accents
  static const Color accentGreen = Color(0xFF39FF14);
  static const Color accentCyan = Color(0xFF00F3FF);
  static const Color accentGlow = Color(0xFF00FFA3);    // selection glow
  static const Color accentDim = Color(0xFF1A3A2A);    // dimmed green tint

  /// Error / strike state
  static const Color strikeRed = Color(0xFFFF003C);
  static const Color strikeRedDim = Color(0xFF3A0010);

  /// Text
  static const Color textPrimary = Color(0xFFE0FFE8);
  static const Color textSecondary = Color(0xFF5A7A60);
  static const Color textGiven = Color(0xFF00F3FF);     // clue digits
  static const Color textPlayer = Color(0xFF39FF14);    // player-entered digits
  static const Color textError = Color(0xFFFF003C);

  /// Borders
  static const Color borderCell = Color(0xFF1E2D22);
  static const Color borderBox = Color(0xFF00F3FF);
  static const Color borderGrid = Color(0xFF2A3F2E);
}

/// Game-wide constants
abstract final class CipherConstants {
  static const int maxStrikes = 3;
  static const int dataFragmentsPerWin = 100;
  static const int boardSize = 9;
  static const int boxSize = 3;

  /// Difficulty: number of cells removed from a solved board
  static const int blanksStealth = 45;   // ~moderate
  static const int blanksEscape = 52;    // ~hard

  /// Timer for Escape Mode (seconds)
  static const int escapeModeSeconds = 600; // 10 minutes
}

/// Font family name (loaded via google_fonts)
abstract final class CipherFonts {
  static const String mono = 'JetBrains Mono';
  static const String fallback = 'Fira Code';
}
