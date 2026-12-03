import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/question_bank.dart';
import '../../data/subjects.dart';
import '../../models/question.dart';
import '../../models/quiz_attempt.dart';
import '../../models/subject.dart';
import '../../services/attempt_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/progress_calculator.dart';
import '../../widgets/learning_widgets.dart';
import 'quiz_screen.dart';

class ProgressTab extends StatelessWidget {
  const ProgressTab({
    super.key,
    required this.attemptsStream,
    required this.onPractice,
    required this.onRetry,
  });

  final Stream<List<QuizAttempt>> attemptsStream;
  final VoidCallback onPractice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: StreamBuilder<List<QuizAttempt>>(
            stream: attemptsStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                final error = snapshot.error;
                final message = error is AttemptException
                    ? error.message
                    : 'We couldn’t load your progress. Please try again.';
                return _ProgressMessage(
                  icon: Icons.cloud_off_rounded,
                  title: 'Progress unavailable',
                  message: message,
                  actionLabel: 'Try again',
                  onAction: onRetry,
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const _ProgressLoading();
              }
              final attempts = snapshot.data ?? const <QuizAttempt>[];
              if (attempts.isEmpty) {
                return _ProgressMessage(
                  icon: Icons.insights_rounded,
                  title: 'Your progress starts here',
                  message: 'Take your first quiz to see your progress',
                  actionLabel: 'Explore practice',
                  onAction: onPractice,
                  extraContent: const _WeakTopicsSection(
                    weakTopics: [],
                    onPractice: null,
                  ),
                );
              }
              final summary = calculateProgress(attempts);
              final weakTopics = calculateWeakTopics(attempts);
              final currentMonth = DateTime.now();
              final completedDays = <int>{
                for (final attempt in attempts)
                  if (attempt.createdAt != null &&
                      attempt.createdAt!.year == currentMonth.year &&
                      attempt.createdAt!.month == currentMonth.month)
                    attempt.createdAt!.day,
              };
              final sortedAttempts = List<QuizAttempt>.of(attempts)
                ..sort((first, second) {
                  if (first.createdAt == null) {
                    return second.createdAt == null ? 0 : 1;
                  }
                  if (second.createdAt == null) return -1;
                  return second.createdAt!.compareTo(first.createdAt!);
                });
              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
                children: [
                  Text(
                    'Your progress',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'See how your viva practice is adding up.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 20),
                  const _SectionTitle(title: 'Practice calendar'),
                  const SizedBox(height: 11),
                  StreakCalendar(
                    completedDays: completedDays,
                    month: currentMonth,
                  ),
                  const SizedBox(height: 20),
                  _SummaryGrid(summary: summary),
                  const SizedBox(height: 24),
                  _SectionTitle(title: 'Weak topics'),
                  const SizedBox(height: 11),
                  _WeakTopicsSection(
                    weakTopics: weakTopics,
                    onPractice: weakTopics.isEmpty
                        ? null
                        : () => _startWeakTopicPractice(context, weakTopics),
                  ),
                  const SizedBox(height: 24),
                  _SectionTitle(title: 'By subject'),
                  const SizedBox(height: 11),
                  _SubjectProgressList(subjects: summary.subjects),
                  const SizedBox(height: 24),
                  _SectionTitle(title: 'Recent attempts'),
                  const SizedBox(height: 11),
                  ...sortedAttempts
                      .take(10)
                      .map((attempt) => _RecentAttemptTile(attempt: attempt)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.summary});

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      _Metric('Total quizzes', '${summary.totalQuizzes}', Icons.quiz_rounded),
      _Metric(
        'Average score',
        '${summary.averagePercentage}%',
        Icons.insights_rounded,
      ),
      _Metric(
        'Best score',
        '${summary.bestPercentage}%',
        Icons.emoji_events_rounded,
      ),
      _Metric(
        'Current streak',
        '${summary.currentStreak} ${summary.currentStreak == 1 ? 'day' : 'days'}',
        Icons.local_fire_department_rounded,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 680 ? 4 : 2;
        final gap = 10.0;
        final cardWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: metrics
              .map(
                (metric) => SizedBox(
                  width: cardWidth,
                  child: _MetricCard(metric: metric),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _Metric {
  const _Metric(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final _Metric metric;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 105),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.6)),
        boxShadow: const [
          BoxShadow(
            color: AppTheme.cardShadowColor,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(metric.icon, color: colors.primary, size: 20),
          const SizedBox(height: 9),
          Text(
            metric.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            metric.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _SubjectProgressList extends StatelessWidget {
  const _SubjectProgressList({required this.subjects});

  final List<SubjectProgress> subjects;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (subjects.isEmpty) {
      return const Text('Complete a quiz to see subject progress.');
    }
    final weakest = subjects.reduce(
      (first, second) =>
          first.averagePercentage <= second.averagePercentage ? first : second,
    );
    final strongest = subjects.reduce(
      (first, second) =>
          first.averagePercentage >= second.averagePercentage ? first : second,
    );

    return Column(
      children: subjects.map((progress) {
        final subject = _subjectFor(progress.subjectId);
        final isWeakest = subjects.length > 1 && progress == weakest;
        final isStrongest = progress == strongest && !isWeakest;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color:
                  subject?.color.withValues(alpha: 0.22) ??
                  colors.outlineVariant,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppTheme.cardShadowColor,
                blurRadius: 11,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: subject == null
                          ? null
                          : LinearGradient(
                              colors: [
                                subject.color,
                                subject.color.withValues(alpha: 0.74),
                              ],
                            ),
                      color: subject == null ? colors.primary : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      subject?.icon ?? Icons.menu_book_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          progress.subjectName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${progress.attemptCount} ${progress.attemptCount == 1 ? 'attempt' : 'attempts'}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (isWeakest)
                    const _ProgressBadge(
                      label: 'Needs practice',
                      color: AppTheme.incorrect,
                    )
                  else if (isStrongest)
                    const _ProgressBadge(
                      label: 'Strong',
                      color: AppTheme.correct,
                    ),
                  const SizedBox(width: 8),
                  Text(
                    '${progress.averagePercentage}%',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress.averagePercentage.clamp(0, 100) / 100,
                  minHeight: 8,
                  backgroundColor: colors.primary.withValues(alpha: 0.12),
                  color: subject?.color ?? colors.primary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _WeakTopicsSection extends StatelessWidget {
  const _WeakTopicsSection({
    required this.weakTopics,
    required this.onPractice,
  });

  final List<WeakTopicProgress> weakTopics;
  final VoidCallback? onPractice;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (weakTopics.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Text(
          'Take a few more quizzes to see your weak topics.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final topic in weakTopics.take(5))
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_stories_rounded, color: colors.error, size: 20),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.topic,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        topic.subjectName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${topic.accuracyPercentage}%',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.error,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 5),
        FilledButton.icon(
          onPressed: onPractice,
          icon: const Icon(Icons.fitness_center_rounded),
          label: const Text('Practice weak topics'),
        ),
      ],
    );
  }
}

void _startWeakTopicPractice(
  BuildContext context,
  List<WeakTopicProgress> weakTopics,
) {
  final questions = <Question>[
    for (final weakTopic in weakTopics.take(5))
      ...shuffledQuestionsFor(
        weakTopic.subjectId,
      ).where((question) => question.topic == weakTopic.topic),
  ]..shuffle(Random());
  if (questions.isEmpty) return;

  final subject = Subject(
    id: 'weak-topics',
    name: 'Weak topics',
    icon: Icons.auto_stories_rounded,
    color: AppTheme.primary,
    questionCount: questions.length,
    paletteIndex: 0,
  );
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => QuizScreen(subject: subject, questions: questions),
    ),
  );
}

class _ProgressBadge extends StatelessWidget {
  const _ProgressBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _RecentAttemptTile extends StatelessWidget {
  const _RecentAttemptTile({required this.attempt});

  final QuizAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final subject = _subjectFor(attempt.subjectId);
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: subject == null
                  ? null
                  : LinearGradient(
                      colors: [
                        subject.color,
                        subject.color.withValues(alpha: 0.74),
                      ],
                    ),
              color: subject == null ? colors.primary : null,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              subject?.icon ?? Icons.menu_book_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attempt.subjectName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${attempt.score}/${attempt.total} · ${relativeAttemptDate(attempt.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '${attempt.percentage}%',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: subject?.color ?? colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: Theme.of(
      context,
    ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
  );
}

class _ProgressMessage extends StatelessWidget {
  const _ProgressMessage({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.extraContent,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final Widget? extraContent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(26),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: AppTheme.cardShadowColor,
                blurRadius: 18,
                offset: Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: colors.primary, size: 44),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 7),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (extraContent != null) ...[
                const SizedBox(height: 18),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: _SectionTitle(title: 'Weak topics'),
                ),
                const SizedBox(height: 9),
                extraContent!,
              ],
              const SizedBox(height: 19),
              FilledButton.icon(
                onPressed: onAction,
                icon: Icon(
                  actionLabel == 'Try again'
                      ? Icons.refresh_rounded
                      : Icons.fitness_center_rounded,
                ),
                label: Text(actionLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressLoading extends StatelessWidget {
  const _ProgressLoading();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 30),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: AppTheme.cardShadowColor,
              blurRadius: 18,
              offset: Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 34,
              height: 34,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              'Gathering your quiz progress…',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

Subject? _subjectFor(String subjectId) {
  for (final subject in subjects) {
    if (subject.id == subjectId) return subject;
  }
  return null;
}
