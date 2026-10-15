import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shared input validation for the login and registration forms.
class AuthValidation {
  AuthValidation._();

  static final RegExp _emailPattern = RegExp(
    r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$",
  );
  static final RegExp _usernamePattern = RegExp(r'^[A-Za-z0-9_]+$');

  static bool isValidEmail(String value) => _emailPattern.hasMatch(value);

  static String? requiredValue(String value, String label) =>
      value.trim().isEmpty ? '$label is required' : null;

  static String? email(String value) {
    final requiredError = requiredValue(value, 'Email');
    if (requiredError != null) return requiredError;
    return isValidEmail(value.trim()) ? null : 'Enter a valid email address';
  }

  static String? loginIdentifier(String value) {
    final identifier = value.trim();
    if (identifier.isEmpty) return 'Username or email is required';
    if (identifier.contains('@')) {
      return isValidEmail(identifier) ? null : 'Enter a valid email address';
    }
    return identifier.length >= 3 ? null : 'Use at least 3 characters';
  }

  static String? username(String value) {
    final username = value.trim();
    if (username.isEmpty) return 'Username is required';
    if (username.length < 3) return 'Use at least 3 characters';
    return _usernamePattern.hasMatch(username)
        ? null
        : 'Use only letters, numbers, and underscores';
  }
}

/// Draws the ruled-paper backdrop used by both authentication screens.
class PaperRulePainter extends CustomPainter {
  const PaperRulePainter(this.brightness);

  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final isDark = brightness == Brightness.dark;
    final rulePaint = Paint()
      ..color = (isDark ? AppTheme.cream : AppTheme.indigo).withValues(
        alpha: isDark ? 0.075 : 0.085,
      )
      ..strokeWidth = 1;
    final marginPaint = Paint()
      ..color = AppTheme.pink.withValues(alpha: isDark ? 0.19 : 0.24)
      ..strokeWidth = 1.2;
    for (double y = 27; y < size.height; y += 31) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rulePaint);
    }
    canvas.drawLine(const Offset(24, 0), Offset(24, size.height), marginPaint);
  }

  @override
  bool shouldRepaint(covariant PaperRulePainter oldDelegate) =>
      oldDelegate.brightness != brightness;
}

/// Presents success and failure messages in the shared neo-brutalist style.
void showAuthMessage(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  final brightness = Theme.of(context).brightness;
  final borderColor = AppTheme.border(brightness);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        padding: EdgeInsets.zero,
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: isError ? AppTheme.pink : AppTheme.teal,
            border: Border.all(
              color: borderColor,
              width: AppTheme.borderWidth,
            ),
            borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
            boxShadow: [AppTheme.hardShadow(brightness)],
          ),
          child: Row(
            children: [
              Icon(
                isError ? Icons.priority_high_rounded : Icons.check_rounded,
                color: AppTheme.ink,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppTheme.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
}
