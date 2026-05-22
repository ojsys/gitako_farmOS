import 'package:flutter/material.dart';

/// Gitako design system — color, type, and shape tokens.
///
/// Sourced from the high-fidelity screen designs in `/screens_download/*`.
/// The signature is Gitako green on warm off-white, with deep forest greens
/// for primary surfaces. Keep this file as the single source of truth — when
/// CSS vars land in `shared/design-tokens.json`, generate this from there.
class GitakoColors {
  GitakoColors._();

  static const Color brand = Color(0xFF2C7A4B); // mid-green wordmark
  static const Color brandDeep = Color(0xFF1F5A38); // forest green primary surface
  static const Color brandDark = Color(0xFF0F3D24);
  static const Color brandSoft = Color(0xFFE6F1EA); // pale green chip / pill bg

  static const Color background = Color(0xFFF6F2E9); // warm off-white app bg
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFF0EBE0);

  static const Color textPrimary = Color(0xFF14241B);
  static const Color textSecondary = Color(0xFF5A6760);
  static const Color textOnDark = Colors.white;

  static const Color border = Color(0xFFE3DCCB);
  static const Color divider = Color(0xFFE8E2D2);

  static const Color success = Color(0xFF1F8B4C);
  static const Color warning = Color(0xFFB8761F); // "watch" status
  static const Color danger = Color(0xFFB23A2B);
  static const Color info = Color(0xFF1F6F8B);
}

class GitakoSpacing {
  GitakoSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class GitakoRadius {
  GitakoRadius._();
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

ThemeData buildGitakoTheme() {
  const seed = GitakoColors.brandDeep;
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: seed,
      primary: seed,
      surface: GitakoColors.surface,
    ),
    scaffoldBackgroundColor: GitakoColors.background,
    fontFamily: 'SF Pro Text', // Flutter falls back gracefully if not bundled
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: GitakoColors.background,
      foregroundColor: GitakoColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: GitakoColors.textPrimary,
      displayColor: GitakoColors.textPrimary,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: GitakoColors.brandDeep,
        foregroundColor: GitakoColors.textOnDark,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GitakoRadius.xl),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: GitakoColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        borderSide: const BorderSide(color: GitakoColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        borderSide: const BorderSide(color: GitakoColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        borderSide: const BorderSide(color: GitakoColors.brandDeep, width: 1.5),
      ),
    ),
    cardTheme: CardThemeData(
      color: GitakoColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
        side: const BorderSide(color: GitakoColors.border),
      ),
    ),
    dividerTheme: const DividerThemeData(color: GitakoColors.divider, thickness: 1),
  );
}
