import '../models/quiz_attempt.dart';

class SubjectProgress {
  const SubjectProgress({
    required this.subjectId,
    required this.subjectName,
    required this.averagePercentage,
    required this.attemptCount,
  });

  final String subjectId;
  final String subjectName;
  final int averagePercentage;
  final int attemptCount;
}

class ProgressSummary {
  const ProgressSummary({
    required this.totalQuizzes,
    required this.averagePercentage,
    required this.bestPercentage,
    required this.currentStreak,
    required this.completedToday,
    required this.subjects,
  });

  final int totalQuizzes;
  final int averagePercentage;
  final int bestPercentage;
  final int currentStreak;
  final bool completedToday;
  final List<SubjectProgress> subjects;
}

class WeakTopicProgress {
  const WeakTopicProgress({
    required this.subjectId,
    required this.subjectName,
    required this.topic,
    required this.answeredCount,
    required this.correctCount,
    required this.accuracyPercentage,
  });

  final String subjectId;
  final String subjectName;
  final String topic;
  final int answeredCount;
  final int correctCount;
  final int accuracyPercentage;
}

List<WeakTopicProgress> calculateWeakTopics(List<QuizAttempt> attempts) {
  final groups = <(String, String), _TopicCounts>{};
  for (final attempt in attempts) {
    for (final result in attempt.questionResults) {
      final subjectId = result.subjectId ?? attempt.subjectId;
      final key = (subjectId, result.topic);
      final counts = groups.putIfAbsent(
        key,
        () => _TopicCounts(
          subjectName: result.subjectName ?? attempt.subjectName,
        ),
      );
      counts.total++;
      if (result.isCorrect) counts.correct++;
    }
  }

  final weakTopics = <WeakTopicProgress>[];
  for (final entry in groups.entries) {
    final counts = entry.value;
    if (counts.total < 3 || counts.correct * 100 >= counts.total * 60) {
      continue;
    }
    weakTopics.add(
      WeakTopicProgress(
        subjectId: entry.key.$1,
        subjectName: counts.subjectName,
        topic: entry.key.$2,
        answeredCount: counts.total,
        correctCount: counts.correct,
        accuracyPercentage: (counts.correct * 100 / counts.total).round(),
      ),
    );
  }
  weakTopics.sort((first, second) {
    final accuracyOrder = (first.correctCount * second.answeredCount).compareTo(
      second.correctCount * first.answeredCount,
    );
    if (accuracyOrder != 0) return accuracyOrder;
    final subjectOrder = first.subjectName.toLowerCase().compareTo(
      second.subjectName.toLowerCase(),
    );
    if (subjectOrder != 0) return subjectOrder;
    final topicOrder = first.topic.toLowerCase().compareTo(
      second.topic.toLowerCase(),
    );
    if (topicOrder != 0) return topicOrder;
    return first.subjectId.compareTo(second.subjectId);
  });
  return List<WeakTopicProgress>.unmodifiable(weakTopics);
}

class _TopicCounts {
  _TopicCounts({required this.subjectName});

  final String subjectName;
  int total = 0;
  int correct = 0;
}

ProgressSummary calculateProgress(List<QuizAttempt> attempts, {DateTime? now}) {
  final currentTime = (now ?? DateTime.now()).toLocal();
  final localDates = attempts
      .map((attempt) => attempt.createdAt?.toLocal())
      .whereType<DateTime>()
      .map((date) => DateTime(date.year, date.month, date.day))
      .toSet();
  final today = DateTime(currentTime.year, currentTime.month, currentTime.day);
  final grouped = <String, List<_SubjectAttemptScore>>{};
  for (final attempt in attempts) {
    if (attempt.subjectId == 'weak-topics' &&
        attempt.questionResults.isNotEmpty) {
      final bySubject = <String, List<QuizQuestionResult>>{};
      for (final result in attempt.questionResults) {
        bySubject
            .putIfAbsent(result.subjectId ?? attempt.subjectId, () => [])
            .add(result);
      }
      for (final entry in bySubject.entries) {
        final results = entry.value;
        final correct = results.where((result) => result.isCorrect).length;
        grouped
            .putIfAbsent(entry.key, () => [])
            .add(
              _SubjectAttemptScore(
                subjectName: results.first.subjectName ?? attempt.subjectName,
                percentage: (correct * 100 / results.length).round(),
              ),
            );
      }
    } else {
      grouped
          .putIfAbsent(attempt.subjectId, () => [])
          .add(
            _SubjectAttemptScore(
              subjectName: attempt.subjectName,
              percentage: attempt.percentage,
            ),
          );
    }
  }
  final subjectProgress =
      grouped.entries.map((entry) {
        final group = entry.value;
        final average =
            group.fold<int>(0, (sum, attempt) => sum + attempt.percentage) /
            group.length;
        return SubjectProgress(
          subjectId: entry.key,
          subjectName: group.first.subjectName,
          averagePercentage: average.round(),
          attemptCount: group.length,
        );
      }).toList()..sort(
        (first, second) => first.subjectName.toLowerCase().compareTo(
          second.subjectName.toLowerCase(),
        ),
      );

  return ProgressSummary(
    totalQuizzes: attempts.length,
    averagePercentage: attempts.isEmpty
        ? 0
        : (attempts.fold<int>(0, (sum, attempt) => sum + attempt.percentage) /
                  attempts.length)
              .round(),
    bestPercentage: attempts.fold<int>(
      0,
      (best, attempt) => attempt.percentage > best ? attempt.percentage : best,
    ),
    currentStreak: _calculateStreak(localDates, today),
    completedToday: localDates.contains(today),
    subjects: subjectProgress,
  );
}

class _SubjectAttemptScore {
  const _SubjectAttemptScore({
    required this.subjectName,
    required this.percentage,
  });

  final String subjectName;
  final int percentage;
}

int _calculateStreak(Set<DateTime> activeDates, DateTime today) {
  var day = activeDates.contains(today)
      ? today
      : DateTime(today.year, today.month, today.day - 1);
  if (!activeDates.contains(day)) return 0;

  var streak = 0;
  while (activeDates.contains(day)) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}

String relativeAttemptDate(DateTime? createdAt, {DateTime? now}) {
  if (createdAt == null) return 'Just now';
  final currentTime = (now ?? DateTime.now()).toLocal();
  final date = createdAt.toLocal();
  final today = DateTime.utc(
    currentTime.year,
    currentTime.month,
    currentTime.day,
  );
  final attemptDay = DateTime.utc(date.year, date.month, date.day);
  final difference = today.difference(attemptDay).inDays;
  if (difference <= 0) return 'Today';
  if (difference == 1) return 'Yesterday';
  return '$difference days ago';
}
