import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firebase_auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/auth_helpers.dart';
import 'login_screen.dart';

/// Minimal destination screen displayed after a successful sign-in.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.user});

  final AuthUser user;

  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuthService.instance.logout();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } on AuthException catch (error) {
      if (!context.mounted) return;
      showAuthMessage(context, error.message, isError: true);
    } catch (error) {
      if (!context.mounted) return;
      showAuthMessage(context, 'Logout failed: $error', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 520),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppTheme.surface(brightness),
              border: Border.all(
                color: AppTheme.border(brightness),
                width: AppTheme.borderWidth,
              ),
              borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
              boxShadow: [AppTheme.hardShadow(brightness)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.school_rounded,
                  color: AppTheme.indigo,
                  size: 54,
                ),
                const SizedBox(height: 14),
                Text(
                  'Welcome, ${user.name}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      _logout(context);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      side: BorderSide(
                        color: AppTheme.border(brightness),
                        width: AppTheme.borderWidth,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppTheme.cornerRadius,
                        ),
                      ),
                    ),
                    child: const Text(
                      'Logout',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
