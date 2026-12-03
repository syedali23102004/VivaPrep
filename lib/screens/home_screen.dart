import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firebase_auth_service.dart';
import '../utils/auth_helpers.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/learning_widgets.dart';
import 'login_screen.dart';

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
    return Scaffold(
      body: SafeArea(
        child: AppContentFrame(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GradientHeroCard(
                  eyebrow: 'VivaPrep',
                  title: 'Welcome, ${user.name}',
                  subtitle: 'Ready to practice for your next viva?',
                  height: 260,
                  colors: const [AppColors.primary, AppColors.sky],
                ),
                const SizedBox(height: 20),
                AppPrimaryButton(
                  label: 'Log out',
                  onPressed: () => _logout(context),
                  showArrow: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
