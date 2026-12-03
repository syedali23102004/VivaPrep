import 'package:flutter/material.dart';

import '../../data/question_bank.dart';
import '../../data/subjects.dart';
import '../../models/subject.dart';
import '../../theme/app_theme.dart';
import 'subject_screen.dart';

class PracticeTab extends StatefulWidget {
  const PracticeTab({super.key});

  @override
  State<PracticeTab> createState() => _PracticeTabState();
}

class _PracticeTabState extends State<PracticeTab> {
  late Future<List<Subject>> _subjectsFuture;

  @override
  void initState() {
    super.initState();
    _subjectsFuture = _loadSubjects();
  }

  Future<List<Subject>> _loadSubjects() async {
    await Future<void>.delayed(Duration.zero);
    try {
      if (questionBank.isEmpty) {
        throw StateError('The local question bank is empty.');
      }
      return List<Subject>.unmodifiable(subjects);
    } catch (error, stackTrace) {
      debugPrint('Could not load local practice data: $error\n$stackTrace');
      rethrow;
    }
  }

  void _retry() {
    setState(() => _subjectsFuture = _loadSubjects());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: FutureBuilder<List<Subject>>(
            future: _subjectsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const _PracticeState(
                  icon: null,
                  message: 'Loading practice subjects…',
                  isLoading: true,
                );
              }
              if (snapshot.hasError) {
                return _PracticeState(
                  icon: Icons.cloud_off_rounded,
                  message: 'Practice subjects could not be loaded.',
                  actionLabel: 'Try again',
                  onAction: _retry,
                );
              }
              final availableSubjects = snapshot.data ?? const <Subject>[];
              if (availableSubjects.isEmpty) {
                return _PracticeState(
                  icon: Icons.menu_book_outlined,
                  message: 'No practice subjects are available yet.',
                  actionLabel: 'Check again',
                  onAction: _retry,
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                children: [
                  Text(
                    'Practice',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Choose a subject. Questions include easy, medium, and hard levels.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 20),
                  for (final subject in availableSubjects) ...[
                    _PracticeSubjectTile(subject: subject),
                    const SizedBox(height: 11),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PracticeState extends StatelessWidget {
  const _PracticeState({
    required this.icon,
    required this.message,
    this.isLoading = false,
    this.actionLabel,
    this.onAction,
  });

  final IconData? icon;
  final String message;
  final bool isLoading;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            const CircularProgressIndicator()
          else if (icon != null)
            Icon(
              icon,
              size: 42,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          const SizedBox(height: 14),
          Text(message, textAlign: TextAlign.center),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    ),
  );
}

class _PracticeSubjectTile extends StatelessWidget {
  const _PracticeSubjectTile({required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final subjectQuestions = questionsFor(subject.id);
    final canPractice = subjectQuestions.isNotEmpty;
    final difficultyCounts = <String, int>{'Easy': 0, 'Medium': 0, 'Hard': 0};
    for (final question in subjectQuestions) {
      final difficulty = question.difficulty.toLowerCase();
      for (final level in difficultyCounts.keys.toList()) {
        if (difficulty == level.toLowerCase()) {
          difficultyCounts[level] = difficultyCounts[level]! + 1;
          break;
        }
      }
    }
    final difficultySummary = difficultyCounts.entries
        .where((entry) => entry.value > 0)
        .map((entry) => '${entry.key} ${entry.value}')
        .join(' · ');
    final tint = Theme.of(context).brightness == Brightness.light
        ? subject.tint ?? subject.color.withValues(alpha: 0.13)
        : subject.color.withValues(alpha: 0.16);
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: canPractice
            ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SubjectScreen(subject: subject),
                ),
              )
            : null,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: AppTheme.cardShadowColor,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(subject.icon, color: subject.color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      canPractice
                          ? '${subjectQuestions.length} questions · $difficultySummary'
                          : 'Questions are not available yet',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: canPractice
                    ? colors.onSurfaceVariant
                    : colors.onSurfaceVariant.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
