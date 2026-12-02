import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared design foundation for mnYet, from the Stitch design system,
/// with typography and spacing benchmarked against professional
/// marketplace / consumer apps (see PR #2 comment for the full audit):
///
/// * Airbnb (Cereal), Uber (Uber Move) and Shopify (Inter) all use one
///   neutral sans tuned for legibility at small sizes; WhatsApp,
///   Instagram and Jumia on Android use the system sans (Roboto).
///   mnYet uses **Inter** — the open-source UI standard used by
///   Shopify, Linear, Figma-era product teams — for the same reason:
///   tall x-height, clear at 12–14px, neutral so listings carry the
///   design, and tabular figures for prices.
/// * Inter (like Poppins before it) has no Ethiopic glyphs, so
///   **Noto Sans Ethiopic** is the fontFamilyFallback: Amharic text
///   from the English / አማርኛ toggle renders in a matching Noto
///   design instead of a mismatched system default.
/// * Type scale follows Material 3 roles (display / headline /
///   title / body / label) with fixed sizes, weights, line heights
///   and letter spacing — screens must use these roles, not ad-hoc
///   fontSize values.
/// * Spacing follows the Material 3 / 8pt grid in [AppSpacing]:
///   one page padding, section gaps and card padding everywhere.
///
/// Colours (unchanged Stitch system): Primary #2C698D · Background
/// white / #F6F8F9 · Text #1A2A33 · Muted #5A6973 (4.5:1 on white) ·
/// Danger #DC3545. The Pacifico script wordmark ("mnYet") is a brand
/// mark for Splash and Sign-in only — it is not a text font.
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

/// 8pt spacing scale (Material 3: layout on 8dp, 4dp half-step only
/// inside components). Every padding / gap in the app comes from
/// here — no ad-hoc 6 / 10 / 14 / 18 / 20 values.
class AppSpacing {
  /// 4 — tight internal gaps (icon-to-label, stacked card lines).
  static const double xs = 4;

  /// 8 — gaps inside a group (heading to its content, chips).
  static const double sm = 8;

  /// 16 — the one horizontal page padding, and card internal padding.
  static const double md = 16;

  /// 24 — gaps between sections / groups on a screen.
  static const double lg = 24;

  /// 32 — major breaks (above a screen title, empty states).
  static const double xl = 32;

  /// The single horizontal page padding used by every screen.
  static const double page = md;

  /// Every primary / secondary button is this tall.
  static const double buttonHeight = 52;

  /// Form fields share one content padding so they align at one
  /// height (~56dp with a floating label).
  static const EdgeInsets fieldPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: md,
  );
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
      fontFamilyFallback: _fallback,
    );
  }

  static List<String> get _fallback {
    final ethiopic = GoogleFonts.notoSansEthiopic().fontFamily;
    return [?ethiopic, 'Noto Sans Ethiopic', 'Roboto'];
  }

  /// One Inter style on the Material 3 scale. [height] is the
  /// absolute line height in dp (M3 sets e.g. body 14/20, 16/24).
  static TextStyle _style(
    double size,
    double height,
    FontWeight weight, {
    Color color = AppColors.text,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: GoogleFonts.inter().fontFamily,
      fontFamilyFallback: _fallback,
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  /// Material 3 type scale in Inter. Roles, not raw sizes:
  /// headline* = screen titles, title* = section / card headings and
  /// app-bar title, body* = reading text, label* = buttons, chips,
  /// nav labels and captions.
  static TextTheme get textTheme {
    return TextTheme(
      displayLarge: _style(57, 64, FontWeight.w700, letterSpacing: -0.25),
      displayMedium: _style(45, 52, FontWeight.w700),
      displaySmall: _style(36, 44, FontWeight.w700),
      headlineLarge: _style(32, 40, FontWeight.w700),
      headlineMedium: _style(28, 36, FontWeight.w700),
      headlineSmall: _style(24, 32, FontWeight.w600),
      titleLarge: _style(22, 28, FontWeight.w600),
      titleMedium: _style(16, 24, FontWeight.w600, letterSpacing: 0.15),
      titleSmall: _style(14, 20, FontWeight.w600, letterSpacing: 0.1),
      bodyLarge: _style(16, 24, FontWeight.w400, letterSpacing: 0.25),
      bodyMedium: _style(14, 20, FontWeight.w400, letterSpacing: 0.25),
      bodySmall: _style(
        12,
        16,
        FontWeight.w400,
        color: AppColors.muted,
        letterSpacing: 0.4,
      ),
      labelLarge: _style(14, 20, FontWeight.w600, letterSpacing: 0.1),
      labelMedium: _style(12, 16, FontWeight.w600, letterSpacing: 0.5),
      labelSmall: _style(11, 16, FontWeight.w500, letterSpacing: 0.5),
    );
  }

  static ThemeData get light {
    final base = ThemeData.light();
    // NOTE: GoogleFonts.interTextTheme() has the same problem
    // Poppins had — it returns material_ui's TextTheme, which
    // Flutter 3.50's ThemeData.copyWith no longer accepts — so the
    // scale above is built directly on the framework TextTheme.
    final theme = textTheme;
    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
    );
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.background,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: theme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: theme.titleLarge?.copyWith(color: Colors.white),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.muted,
        selectedLabelStyle: theme.labelMedium?.copyWith(
          color: AppColors.primary,
        ),
        unselectedLabelStyle: theme.labelMedium?.copyWith(
          color: AppColors.muted,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          textStyle: theme.labelLarge?.copyWith(color: Colors.white),
          shape: buttonShape,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          textStyle: theme.labelLarge?.copyWith(color: Colors.white),
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary),
          minimumSize: const Size(64, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          textStyle: theme.labelLarge?.copyWith(color: AppColors.primary),
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: theme.labelLarge?.copyWith(color: AppColors.primary),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: AppSpacing.fieldPadding,
        labelStyle: theme.bodyMedium?.copyWith(color: AppColors.muted),
        hintStyle: theme.bodyMedium?.copyWith(color: AppColors.muted),
        errorStyle: theme.bodySmall?.copyWith(color: AppColors.danger),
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
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      chipTheme: ChipThemeData(
        labelStyle: theme.labelMedium?.copyWith(color: AppColors.text),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      ),
    );
  }
}
