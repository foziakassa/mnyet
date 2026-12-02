import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared design foundation for mnYet, from the Stitch design system.
///
/// Primary: #2C698D · Background: white / #F6F8F9 · Text: #1A2A33
/// Muted: #5A6973 (darkened from #6B7A85 so secondary text meets 4.5:1
/// contrast on white) · Danger: #DC3545 (sale badges / destructive only).
/// Font: Poppins everywhere. The script wordmark ("mnYet") is the only
/// exception and lives in [AppTheme.wordmarkStyle].
class AppColors {
  static const Color primary = Color(0xFF2C698D);
  static const Color primaryDark = Color(0xFF1E5B7A);
  static const Color background = Colors.white;
  static const Color surface = Color(0xFFF6F8F9);
  static const Color text = Color(0xFF1A2A33);
  static const Color muted = Color(0xFF5A6973);
  static const Color border = Color(0xFFD9E2E8);
  static const Color danger = Color(0xFFDC3545);
  static const Color sale = Color(0xFFFFB300);
}

class AppTheme {
  static const double radius = 12;
  static const double cardRadius = 16;

  /// Script wordmark, splash and sign-in screens only.
  static TextStyle wordmarkStyle({double fontSize = 56, Color? color}) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
      color: color ?? Colors.white,
      fontFamily: GoogleFonts.pacifico().fontFamily,
    );
  }

  static ThemeData get light {
    final base = ThemeData.light();
    // NOTE: GoogleFonts.poppinsTextTheme() returns material_ui's TextTheme,
    // which Flutter 3.50's ThemeData.copyWith no longer accepts, so the
    // Poppins family is applied onto the framework TextTheme instead.
    final textTheme = base.textTheme.apply(
      fontFamily: GoogleFonts.poppins().fontFamily,
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    );
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.background,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.muted,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.background,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
    );
  }
}
