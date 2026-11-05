import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color primary = Color(0xFF10B981);
  static const Color primaryDark = Color(0xFF059669);
  static const Color lightBackground = Color(0xFFEEF2F9);
  static const Color lightSurface = Colors.white;
  static const Color lightText = Color(0xFF1E293B);
  static const Color lightSecondary = Color(0xFF64748B);
  static const Color lightBorder = Color(0xFFE7ECF3);
  static const Color darkBackground = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF131C2E);
  static const Color darkText = Color(0xFFF1F5F9);
  static const Color darkSecondary = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF1F2A44);
  static const Color error = Color(0xFFEF4444);
  static const Color subjectBlue = Color(0xFF3B82F6);
  static const Color subjectViolet = Color(0xFF8B5CF6);
  static const Color subjectAmber = Color(0xFFF59E0B);
  static const Color subjectCyan = Color(0xFF06B6D4);
  static const Color subjectRose = Color(0xFFEC4899);
  static const Color subjectIndigo = Color(0xFF6366F1);
  static const Color subjectTeal = Color(0xFF14B8A6);
  static const Color subjectOrange = Color(0xFFF97316);
  static const Color subjectLime = Color(0xFF65A30D);
  static const Color subjectSky = Color(0xFF0EA5E9);
  static const Color subjectPurple = Color(0xFFA855F7);
  static const Color subjectRed = Color(0xFFEF4444);
  static const Color subjectEmerald = Color(0xFF10B981);
  static const Color subjectSlate = Color(0xFF64748B);
  static const Color subjectYellow = Color(0xFFEAB308);
  static const Color soonDesaturation = Color(0xFF46546A);
  static const Color bannerStart = Color(0xFF34D399);
  static const Color bannerEnd = Color(0xFF0D9488);
  static const Color bannerForeground = Colors.white;
  static const Color bannerOverlay = Color(0x2EFFFFFF);
  static const Color bannerBorder = Color(0x3DFFFFFF);
  static const Color correct = Color(0xFF16A34A);
  static const Color correctTint = Color(0xFFEAF8EF);
  static const Color incorrect = Color(0xFFDC4C4C);
  static const Color incorrectTint = Color(0xFFFFEEEE);
  static const Color cardShadowColor = Color(0x0C1E293B);
  static const Color subjectCardForeground = Colors.white;
  static const Color subjectCardIconTint = Color(0x38FFFFFF);
  static const Color subjectCardIconDecoration = Color(0x26FFFFFF);
  static const Color subjectCardSecondaryText = Color(0xD6FFFFFF);
  static const Color subjectCardBadgeTint = Color(0x33FFFFFF);
  static const Color subjectCardBadgeBorder = Color(0x59FFFFFF);
  static const List<(Color, Color)> subjectGradients = [
    (Color(0xFF2563EB), Color(0xFF1D4ED8)),
    (Color(0xFF9333EA), Color(0xFF6D28D9)),
    (Color(0xFF0F9F8A), Color(0xFF0F766E)),
    (Color(0xFFF97316), Color(0xFFC2410C)),
    (Color(0xFF0891B2), Color(0xFF155E75)),
    (Color(0xFF4F46E5), Color(0xFF3730A3)),
    (Color(0xFFDB2777), Color(0xFF9D174D)),
    (Color(0xFF059669), Color(0xFF047857)),
    (Color(0xFFEA580C), Color(0xFF9A3412)),
    (Color(0xFF65A30D), Color(0xFF3F6212)),
    (Color(0xFF0284C7), Color(0xFF075985)),
    (Color(0xFF9333EA), Color(0xFF6B21A8)),
    (Color(0xFFDC2626), Color(0xFF991B1B)),
    (Color(0xFF16A34A), Color(0xFF166534)),
    (Color(0xFF475569), Color(0xFF334155)),
    (Color(0xFFCA8A04), Color(0xFF854D0E)),
  ];
  static const List<Color> subjectPastels = [
    Color(0xFFEAF3FF),
    Color(0xFFF1ECFF),
    Color(0xFFE7F8F3),
    Color(0xFFFFF4DF),
    Color(0xFFE7F8FC),
    Color(0xFFEEF0FF),
    Color(0xFFFFEAF3),
    Color(0xFFE5F8F2),
    Color(0xFFFFEEE5),
    Color(0xFFF1F8E8),
    Color(0xFFEAF7FF),
    Color(0xFFF6EBFF),
    Color(0xFFFFEEEE),
    Color(0xFFEBF8EE),
    Color(0xFFF0F2F5),
    Color(0xFFFFF8DC),
  ];
  static const double cornerRadius = 16;

  static ThemeData get light => _theme(Brightness.light);
  static ThemeData get dark => _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final foreground = isDark ? darkText : lightText;
    final secondary = isDark ? darkSecondary : lightSecondary;
    final surface = isDark ? darkSurface : lightSurface;
    final border = isDark ? darkBorder : lightBorder;
    final accent = isDark ? const Color(0xFF34D399) : primary;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: accent,
          brightness: brightness,
        ).copyWith(
          primary: accent,
          onPrimary: Colors.white,
          secondary: accent,
          surface: surface,
          onSurface: foreground,
          onSurfaceVariant: secondary,
          outline: border,
          outlineVariant: border,
          error: error,
          onError: Colors.white,
        );

    final baseTextTheme =
        (isDark
                ? Typography.material2021().white
                : Typography.material2021().black)
            .apply(
              bodyColor: foreground,
              displayColor: foreground,
              fontFamily: 'Poppins',
            );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? darkBackground : lightBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? darkBackground : lightBackground,
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: foreground,
          fontFamily: 'Poppins',
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      textTheme: baseTextTheme.copyWith(
        headlineSmall: baseTextTheme.headlineSmall?.copyWith(
          color: foreground,
          fontSize: 28,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          color: secondary,
          fontSize: 14,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(color: foreground),
        labelMedium: baseTextTheme.labelMedium?.copyWith(
          color: foreground,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: secondary, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 15,
        ),
        prefixIconColor: secondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: BorderSide(color: accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: const BorderSide(color: error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: const BorderSide(color: error, width: 2),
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
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? const Color(0xFF34D399) : primaryDark,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
