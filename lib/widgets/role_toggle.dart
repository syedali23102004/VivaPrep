import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class RoleToggle extends StatelessWidget {
  const RoleToggle({
    super.key,
    required this.selectedRole,
    required this.onChanged,
  });

  final String selectedRole;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface(brightness),
        border: Border.all(
          color: AppTheme.border(brightness),
          width: AppTheme.borderWidth,
        ),
        borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
        boxShadow: [AppTheme.hardShadow(brightness)],
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _RoleTab(
            label: 'Student',
            icon: Icons.menu_book_rounded,
            isSelected: selectedRole == 'Student',
            onTap: () => onChanged('Student'),
          ),
          const SizedBox(width: 5),
          _RoleTab(
            label: 'Teacher',
            icon: Icons.cast_for_education_rounded,
            isSelected: selectedRole == 'Teacher',
            onTap: () => onChanged('Teacher'),
          ),
        ],
      ),
    );
  }
}

class _RoleTab extends StatelessWidget {
  const _RoleTab({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            constraints: const BoxConstraints(minHeight: 48),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.indigo : Colors.transparent,
              border: Border.all(
                color: isSelected
                    ? AppTheme.border(brightness)
                    : Colors.transparent,
                width: AppTheme.borderWidth,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: isSelected
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurface,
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
