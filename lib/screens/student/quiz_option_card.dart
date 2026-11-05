import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class QuizOptionCard extends StatelessWidget {
  const QuizOptionCard({
    super.key,
    required this.letter,
    required this.text,
    required this.onTap,
    this.isSelected = false,
    this.isCorrect = false,
    this.isWrong = false,
    this.isLocked = false,
  });

  final String letter;
  final String text;
  final VoidCallback onTap;
  final bool isSelected;
  final bool isCorrect;
  final bool isWrong;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final Color? stateColor = isCorrect
        ? AppTheme.correct
        : isWrong
        ? AppTheme.incorrect
        : null;
    final borderColor = stateColor ?? colors.outlineVariant;
    final backgroundColor = isCorrect
        ? AppTheme.correctTint
        : isWrong
        ? AppTheme.incorrectTint
        : colors.surface;
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: isLocked ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: borderColor,
              width: stateColor != null ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isCorrect
                      ? AppTheme.correctTint
                      : isWrong
                      ? AppTheme.incorrectTint
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  letter,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: stateColor ?? colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (isCorrect)
                Icon(Icons.check_circle_rounded, color: colors.primary)
              else if (isWrong)
                Icon(Icons.cancel_rounded, color: colors.error),
            ],
          ),
        ),
      ),
    );
  }
}
