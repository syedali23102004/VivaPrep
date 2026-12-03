import 'package:flutter/material.dart';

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

  static String? name(String value) {
    final requiredError = requiredValue(value, 'Full name');
    if (requiredError != null) return requiredError;
    final name = value.trim();
    if (name.length < 2) return 'Use at least 2 characters';
    if (name.length > 100) return 'Use no more than 100 characters';
    if (RegExp(r'[0-9]').hasMatch(name)) {
      return 'Use letters and spaces for your name';
    }
    return null;
  }

  static String? email(String value) {
    final requiredError = requiredValue(value, 'Email');
    if (requiredError != null) return requiredError;
    final email = value.trim();
    if (!isValidEmail(email)) return 'Enter a valid email address';
    final localPart = email.split('@').first;
    if (localPart.startsWith('.') ||
        localPart.endsWith('.') ||
        localPart.contains('..')) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? loginIdentifier(String value) {
    final identifier = value.trim();
    if (identifier.isEmpty) return 'Username or email is required';
    return identifier.contains('@') ? email(identifier) : username(identifier);
  }

  static String? username(String value) {
    final username = value.trim();
    if (username.isEmpty) return 'Username is required';
    if (username.length < 3) return 'Use at least 3 characters';
    if (username.length > 20) return 'Use no more than 20 characters';
    return _usernamePattern.hasMatch(username)
        ? null
        : 'Use only letters, numbers, and underscores';
  }

  static List<bool> passwordRules(String value) => [
    value.length >= 8,
    RegExp(r'[A-Z]').hasMatch(value),
    RegExp(r'[a-z]').hasMatch(value),
    RegExp(r'[0-9]').hasMatch(value),
    RegExp(r'[^\w\s]|_').hasMatch(value),
  ];
}

void showAuthMessage(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 2,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                color: isError
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF34D399),
                size: 21,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
}
