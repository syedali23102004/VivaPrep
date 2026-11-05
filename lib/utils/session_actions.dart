import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firebase_auth_service.dart';
import 'auth_helpers.dart';

Future<void> logoutFromSession(BuildContext context) async {
  try {
    await FirebaseAuthService.instance.logout();
  } on AuthException catch (error) {
    if (!context.mounted) return;
    showAuthMessage(context, error.message, isError: true);
  } catch (error) {
    if (!context.mounted) return;
    showAuthMessage(context, 'Logout failed: $error', isError: true);
  }
}
