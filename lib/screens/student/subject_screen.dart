import 'package:flutter/material.dart';

import '../../data/question_bank.dart';
import '../../models/subject.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_buttons.dart';
import 'flashcard_screen.dart';
import 'quiz_screen.dart';

class SubjectScreen extends StatelessWidget {
  const SubjectScreen({super.key, required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final subjectTint = Theme.of(context).brightness == Brightness.light
        ? subject.tint ?? subject.color.withValues(alpha: 0.13)
        : subject.color.withValues(alpha: 0.16);
    return Scaffold(
      appBar: AppBar(title: Text(subject.name)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Hero(
                    tag: 'subject-icon-${subject.id}',
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: subjectTint,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Icon(
                          subject.icon,
                          color: subject.color,
                          size: 38,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    subject.name,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$kQuizLength questions · No time limit',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: colors.outlineVariant),
                      boxShadow: const [
                        BoxShadow(
                          color: AppTheme.cardShadowColor,
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      '$kQuizLength questions',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppPrimaryButton(
                    label: 'Start quiz',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => QuizScreen(subject: subject),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  AppSecondaryButton(
                    label: 'Flashcards',
                    icon: const Icon(Icons.style_outlined),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FlashcardScreen(subject: subject),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
