import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/session_actions.dart';
import '../../widgets/profile_avatar.dart';

class StudentProfileTab extends StatelessWidget {
  const StudentProfileTab({
    super.key,
    required this.user,
    required this.isDarkMode,
    required this.onThemeModeChanged,
  });

  final AuthUser user;
  final bool isDarkMode;
  final Future<void> Function(bool) onThemeModeChanged;

  Future<void> _changeTheme(BuildContext context, bool isDarkMode) async {
    try {
      await onThemeModeChanged(isDarkMode);
      if (!context.mounted) return;
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Could not save theme preference: $error')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 28),
            children: [
              Text(
                'Your profile',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Your account details in one place.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.outlineVariant),
                  boxShadow: const [
                    BoxShadow(
                      color: AppTheme.cardShadowColor,
                      blurRadius: 12,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ProfileAvatar(name: user.name, size: 58),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 7),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  user.role,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: colors.primary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.outlineVariant),
                        boxShadow: const [
                          BoxShadow(
                            color: AppTheme.cardShadowColor,
                            blurRadius: 12,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: SwitchListTile(
                        value: isDarkMode,
                        onChanged: (value) => _changeTheme(context, value),
                        secondary: Icon(
                          isDarkMode
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: colors.primary,
                        ),
                        title: const Text('Dark mode'),
                        subtitle: const Text(
                          'Choose your preferred appearance',
                        ),
                        activeThumbColor: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Divider(color: colors.outlineVariant),
                    const SizedBox(height: 6),
                    _ProfileDetail(
                      icon: Icons.alternate_email_rounded,
                      label: 'Username',
                      value: user.username.isEmpty ? 'Not set' : user.username,
                    ),
                    _ProfileDetail(
                      icon: Icons.mail_outline_rounded,
                      label: 'Email',
                      value: user.email.isEmpty ? 'Not set' : user.email,
                    ),
                    _ProfileDetail(
                      icon: Icons.badge_outlined,
                      label: 'Role',
                      value: user.role,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 54,
                child: OutlinedButton.icon(
                  onPressed: () => logoutFromSession(context),
                  icon: Icon(Icons.logout_rounded, color: colors.error),
                  label: Text(
                    'Log out',
                    style: TextStyle(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: colors.error.withValues(alpha: 0.08),
                    side: BorderSide(
                      color: colors.error.withValues(alpha: 0.22),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: colors.onSurfaceVariant),
          const SizedBox(width: 12),
          SizedBox(
            width: 82,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
