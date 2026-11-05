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

ProgressSummary calculateProgress(List<QuizAttempt> attempts, {DateTime? now}) {
  final currentTime = (now ?? DateTime.now()).toLocal();
  final localDates = attempts
      .map((attempt) => attempt.createdAt?.toLocal())
      .whereType<DateTime>()
      .map((date) => DateTime(date.year, date.month, date.day))
      .toSet();
  final today = DateTime(currentTime.year, currentTime.month, currentTime.day);
  final grouped = <String, List<QuizAttempt>>{};
  for (final attempt in attempts) {
    grouped.putIfAbsent(attempt.subjectId, () => []).add(attempt);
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
