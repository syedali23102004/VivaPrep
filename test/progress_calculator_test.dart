import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/quiz_attempt.dart';
import 'package:flutter_application_1/utils/progress_calculator.dart';

QuizAttempt _attempt({
  required String id,
  required String subjectId,
  required int percentage,
  DateTime? createdAt,
  String? subjectName,
}) => QuizAttempt(
  id: id,
  studentId: 'student-1',
  subjectId: subjectId,
  subjectName: subjectName ?? subjectId,
  score: percentage,
  total: 100,
  percentage: percentage,
  createdAt: createdAt,
);

void main() {
  test('QuizAttempt serializes createdAt as a Firestore Timestamp', () {
    final createdAt = DateTime(2026, 10, 17, 12);
    final attempt = _attempt(
      id: 'attempt-1',
      subjectId: 'oop',
      percentage: 84,
      createdAt: createdAt,
    );

    final map = attempt.toMap();
    expect(map['createdAt'], isA<Timestamp>());
    final restored = QuizAttempt.fromMap(map);
    expect(restored.id, attempt.id);
    expect(restored.studentId, attempt.studentId);
    expect(restored.createdAt, createdAt);

    final pending = QuizAttempt.fromMap({...map, 'createdAt': null});
    expect(pending.createdAt, isNull);
  });

  group('calculateProgress', () {
    final now = DateTime(2026, 10, 17, 16);

    test('handles zero attempts, all correct, and all wrong attempts', () {
      final empty = calculateProgress(const [], now: now);
      expect(empty.totalQuizzes, 0);
      expect(empty.averagePercentage, 0);
      expect(empty.bestPercentage, 0);

      final allCorrect = calculateProgress([
        _attempt(id: 'c1', subjectId: 'oop', percentage: 100, createdAt: now),
        _attempt(id: 'c2', subjectId: 'oop', percentage: 100, createdAt: now),
      ], now: now);
      expect(allCorrect.averagePercentage, 100);
      expect(allCorrect.bestPercentage, 100);

      final allWrong = calculateProgress([
        _attempt(id: 'w1', subjectId: 'oop', percentage: 0, createdAt: now),
        _attempt(id: 'w2', subjectId: 'oop', percentage: 0, createdAt: now),
      ], now: now);
      expect(allWrong.averagePercentage, 0);
      expect(allWrong.bestPercentage, 0);
    });

    test(
      'calculates averages, best score, subject attempts, and today goal',
      () {
        final summary = calculateProgress([
          _attempt(
            id: 'a',
            subjectId: 'algorithms',
            subjectName: 'Algorithms',
            percentage: 60,
            createdAt: now,
          ),
          _attempt(
            id: 'b',
            subjectId: 'algorithms',
            subjectName: 'Algorithms',
            percentage: 80,
            createdAt: now.subtract(const Duration(days: 1)),
          ),
          _attempt(
            id: 'c',
            subjectId: 'oop',
            subjectName: 'OOP',
            percentage: 90,
            createdAt: now.subtract(const Duration(days: 2)),
          ),
        ], now: now);

        expect(summary.totalQuizzes, 3);
        expect(summary.averagePercentage, 77);
        expect(summary.bestPercentage, 90);
        expect(summary.completedToday, isTrue);
        expect(summary.currentStreak, 3);
        expect(summary.subjects, hasLength(2));
        expect(
          summary.subjects
              .singleWhere((subject) => subject.subjectId == 'algorithms')
              .averagePercentage,
          70,
        );
      },
    );

    test('continues a streak from yesterday but breaks after a missed day', () {
      final yesterday = now.subtract(const Duration(days: 1));
      final ongoing = calculateProgress([
        _attempt(
          id: 'yesterday',
          subjectId: 'oop',
          percentage: 70,
          createdAt: yesterday,
        ),
        _attempt(
          id: 'two-days',
          subjectId: 'oop',
          percentage: 70,
          createdAt: now.subtract(const Duration(days: 2)),
        ),
      ], now: now);
      final broken = calculateProgress([
        _attempt(
          id: 'old',
          subjectId: 'oop',
          percentage: 70,
          createdAt: now.subtract(const Duration(days: 3)),
        ),
      ], now: now);

      expect(ongoing.completedToday, isFalse);
      expect(ongoing.currentStreak, 2);
      expect(broken.currentStreak, 0);
    });

    test(
      'ignores pending timestamps for streak and averages zero attempts safely',
      () {
        final summary = calculateProgress([
          _attempt(id: 'pending', subjectId: 'oop', percentage: 80),
        ], now: now);

        expect(summary.totalQuizzes, 1);
        expect(summary.averagePercentage, 80);
        expect(summary.currentStreak, 0);
        expect(summary.completedToday, isFalse);

        final empty = calculateProgress(const [], now: now);
        expect(empty.totalQuizzes, 0);
        expect(empty.averagePercentage, 0);
        expect(empty.bestPercentage, 0);
        expect(empty.subjects, isEmpty);
      },
    );
  });

  test('formats attempt dates in local calendar days', () {
    final now = DateTime(2026, 10, 17, 16);

    expect(relativeAttemptDate(now, now: now), 'Today');
    expect(
      relativeAttemptDate(now.subtract(const Duration(days: 1)), now: now),
      'Yesterday',
    );
    expect(
      relativeAttemptDate(now.subtract(const Duration(days: 3)), now: now),
      '3 days ago',
    );
    expect(relativeAttemptDate(null, now: now), 'Just now');
  });
}
