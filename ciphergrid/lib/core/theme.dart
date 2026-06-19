import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants.dart';

/// CipherGrid's cyberpunk terminal theme.
/// Monospace fonts strictly enforced throughout.
final ThemeData cipherTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: CipherColors.bgDeep,
  colorScheme: const ColorScheme.dark(
    primary: CipherColors.accentGreen,
    secondary: CipherColors.accentCyan,
    error: CipherColors.strikeRed,
    surface: CipherColors.bgCharcoal,
    onPrimary: CipherColors.bgDeep,
    onSecondary: CipherColors.bgDeep,
    onSurface: CipherColors.textPrimary,
    onError: CipherColors.textPrimary,
  ),
  textTheme: GoogleFonts.jetBrainsMonoTextTheme(
    const TextTheme(
      displayLarge: TextStyle(
        color: CipherColors.accentGreen,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: 4,
      ),
      displayMedium: TextStyle(
        color: CipherColors.accentCyan,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 3,
      ),
      bodyLarge: TextStyle(
        color: CipherColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 1,
      ),
      bodyMedium: TextStyle(
        color: CipherColors.textSecondary,
        fontSize: 14,
        letterSpacing: 0.5,
      ),
      labelLarge: TextStyle(
        color: CipherColors.accentGreen,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
      ),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.transparent,
      foregroundColor: CipherColors.accentGreen,
      side: const BorderSide(color: CipherColors.accentGreen, width: 1.5),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      textStyle: GoogleFonts.jetBrainsMono(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 3,
      ),
    ),
  ),
  dividerColor: CipherColors.borderCell,
  iconTheme: const IconThemeData(color: CipherColors.accentGreen),
);
