import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color ink = Color(0xFF111111);
  static const Color indigo = Color(0xFF4F46E5);
  static const Color amber = Color(0xFFFBBF24);
  static const Color teal = Color(0xFF14B8A6);
  static const Color pink = Color(0xFFFF6B9D);
  static const Color cream = Color(0xFFFFF6E5);
  static const Color night = Color(0xFF14121F);
  static const Color nightSheet = Color(0xFF211E2D);

  static const double borderWidth = 2.5;
  static const double cornerRadius = 14;
  static const Offset shadowOffset = Offset(5, 5);

  static ThemeData get light => _theme(Brightness.light);
  static ThemeData get dark => _theme(Brightness.dark);

  static Color border(Brightness brightness) =>
      brightness == Brightness.dark ? cream : ink;

  static Color surface(Brightness brightness) =>
      brightness == Brightness.dark ? nightSheet : cream;

  static BoxShadow hardShadow(Brightness brightness) =>
      BoxShadow(color: border(brightness), offset: shadowOffset, blurRadius: 0);

  static BorderSide hardBorder(Brightness brightness) =>
      BorderSide(color: border(brightness), width: borderWidth);

  static ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final foreground = isDark ? cream : ink;
    final canvas = isDark ? night : cream;
    final fieldSurface = isDark ? night : const Color(0xFFFFFBF3);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: indigo,
          brightness: brightness,
        ).copyWith(
          primary: indigo,
          onPrimary: Colors.white,
          secondary: teal,
          onSecondary: ink,
          tertiary: amber,
          onTertiary: ink,
          surface: surface(brightness),
          onSurface: foreground,
          error: pink,
          onError: ink,
        );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      textTheme:
          (isDark
                  ? Typography.material2021().white
                  : Typography.material2021().black)
              .apply(bodyColor: foreground, displayColor: foreground)
              .apply(fontFamily: 'Poppins'),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldSurface,
        hintStyle: TextStyle(
          fontFamily: 'Poppins',
          color: foreground.withValues(alpha: 0.55),
          fontSize: 13,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: hardBorder(brightness),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: hardBorder(brightness),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: const BorderSide(color: indigo, width: borderWidth),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: BorderSide(color: pink, width: borderWidth),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
          borderSide: BorderSide(color: pink, width: borderWidth),
        ),
      ),
    );
  }
}
