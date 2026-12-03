import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static const Color primary = AppColors.primary;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color lightBackground = AppColors.background;
  static const Color lightSurface = AppColors.surface;
  static const Color lightText = AppColors.ink;
  static const Color lightSecondary = AppColors.muted;
  static const Color lightBorder = AppColors.border;
  static const Color darkBackground = AppColors.darkBackground;
  static const Color darkSurface = AppColors.darkSurface;
  static const Color darkText = AppColors.darkInk;
  static const Color darkSecondary = AppColors.darkMuted;
  static const Color darkBorder = AppColors.darkBorder;
  static const Color error = AppColors.error;
  static const Color subjectBlue = AppColors.sky;
  static const Color subjectViolet = AppColors.lavender;
  static const Color subjectAmber = Color(0xFFE7B85B);
  static const Color subjectCyan = AppColors.sky;
  static const Color subjectRose = AppColors.pink;
  static const Color subjectIndigo = AppColors.lavender;
  static const Color subjectTeal = Color(0xFF9BCDB7);
  static const Color subjectOrange = Color(0xFFE6B89C);
  static const Color subjectLime = AppColors.primaryDark;
  static const Color subjectSky = AppColors.sky;
  static const Color subjectPurple = AppColors.lavender;
  static const Color subjectRed = AppColors.error;
  static const Color subjectEmerald = AppColors.success;
  static const Color subjectSlate = AppColors.muted;
  static const Color subjectYellow = AppColors.primaryDark;
  static const Color soonDesaturation = Color(0xFF46546A);
  static const Color bannerStart = AppColors.primary;
  static const Color bannerEnd = AppColors.sky;
  static const Color bannerForeground = AppColors.ink;
  static const Color bannerOverlay = Color(0x4DFFFFFF);
  static const Color bannerBorder = Color(0x66FFFFFF);
  static const Color correct = AppColors.success;
  static const Color correctTint = Color(0xFFEAF2D6);
  static const Color incorrect = AppColors.error;
  static const Color incorrectTint = Color(0xFFFFEEEE);
  static const Color cardShadowColor = AppColors.shadow;
  static const Color subjectCardForeground = AppColors.ink;
  static const Color subjectCardIconTint = Color(0x66FFFFFF);
  static const Color subjectCardIconDecoration = Color(0x24111111);
  static const Color subjectCardSecondaryText = Color(0xB3111111);
  static const Color subjectCardBadgeTint = Color(0x33FFFFFF);
  static const Color subjectCardBadgeBorder = Color(0x59FFFFFF);
  static const List<(Color, Color)> subjectGradients = [
    (Color(0xFFDCEF9A), Color(0xFFC6E84A)),
    (Color(0xFFD9CCFF), Color(0xFFA78BFA)),
    (Color(0xFFD8E9F8), Color(0xFFA9C7E8)),
    (Color(0xFFFFD6E8), Color(0xFFF9B4D6)),
    (Color(0xFFDDEFE5), Color(0xFF9BCDB7)),
    (Color(0xFFE2E3FF), Color(0xFFB6B8F4)),
    (Color(0xFFFFE6D8), Color(0xFFE6B89C)),
    (Color(0xFFE6F0CC), Color(0xFFB8D875)),
    (Color(0xFFD9EDF0), Color(0xFF9ECFD4)),
    (Color(0xFFF6DFF0), Color(0xFFD9A9C9)),
    (Color(0xFFE1EAF4), Color(0xFFA9C7E8)),
    (Color(0xFFE9DFFF), Color(0xFFC5B1F7)),
    (Color(0xFFF8DEDE), Color(0xFFE7AAAA)),
    (Color(0xFFDDEFE5), Color(0xFF9BCDB7)),
    (Color(0xFFE9E9E4), Color(0xFFC9C9C0)),
    (Color(0xFFF6EDCC), Color(0xFFE4D078)),
  ];
  static const List<Color> subjectPastels = [
    Color(0xFFEAF3D7),
    Color(0xFFF1ECFF),
    Color(0xFFE7F1FA),
    Color(0xFFFFEAF3),
    Color(0xFFE7F2EB),
    Color(0xFFEEF0FF),
    Color(0xFFFFEAF3),
    Color(0xFFE5F2EB),
    Color(0xFFFFEEE5),
    Color(0xFFF1F5E5),
    Color(0xFFEAF2F8),
    Color(0xFFF6EBFF),
    Color(0xFFFFEEEE),
    Color(0xFFEBF8EE),
    Color(0xFFF0F0EC),
    Color(0xFFFFF8DC),
  ];
  static const double cornerRadius = 18;

  static ThemeData get light => _theme(Brightness.light);
  static ThemeData get dark => _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final foreground = isDark ? darkText : lightText;
    final secondary = isDark ? darkSecondary : lightSecondary;
    final surface = isDark ? darkSurface : lightSurface;
    final border = isDark ? darkBorder : lightBorder;
    final accent = isDark ? const Color(0xFFA8CF2E) : primary;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: accent,
          brightness: brightness,
        ).copyWith(
          primary: accent,
          onPrimary: AppColors.ink,
          secondary: AppColors.lavender,
          surface: surface,
          onSurface: foreground,
          onSurfaceVariant: secondary,
          outline: border,
          outlineVariant: border,
          error: error,
          onError: Colors.white,
        );
    final baseTextTheme = GoogleFonts.urbanistTextTheme(
      (isDark
              ? Typography.material2021().white
              : Typography.material2021().black)
          .apply(bodyColor: foreground, displayColor: foreground),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? darkBackground : lightBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? darkBackground : lightBackground,
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: GoogleFonts.urbanist(
          color: foreground,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: AppTextStyles.display.copyWith(color: foreground),
        headlineLarge: AppTextStyles.heading.copyWith(color: foreground),
        headlineSmall: AppTextStyles.heading.copyWith(
          color: foreground,
          fontSize: 28,
        ),
        titleLarge: AppTextStyles.title.copyWith(color: foreground),
        titleMedium: AppTextStyles.title.copyWith(
          color: foreground,
          fontSize: 17,
        ),
        bodyLarge: AppTextStyles.body.copyWith(color: foreground),
        bodyMedium: AppTextStyles.body.copyWith(
          color: foreground,
          fontSize: 14,
        ),
        bodySmall: AppTextStyles.muted.copyWith(color: secondary),
        labelLarge: AppTextStyles.label.copyWith(
          color: foreground,
          fontSize: 14,
        ),
        labelMedium: AppTextStyles.label.copyWith(color: foreground),
        labelSmall: AppTextStyles.muted.copyWith(
          color: secondary,
          fontSize: 11,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: GoogleFonts.urbanist(color: secondary, fontSize: 15),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 17,
        ),
        prefixIconColor: secondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: const BorderSide(
            color: AppColors.primaryDark,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: const BorderSide(color: error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: const BorderSide(color: error, width: 1.5),
        ),
        errorStyle: const TextStyle(color: error, fontSize: 12, height: 1.35),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accent;
          return null;
        }),
        side: BorderSide(color: border),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        margin: EdgeInsets.zero,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? AppColors.primary : AppColors.lavender,
          textStyle: GoogleFonts.urbanist(fontWeight: FontWeight.w700),
        ),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1),
    );
  }
}
