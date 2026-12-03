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
  List<QuizQuestionResult> questionResults = const [],
}) => QuizAttempt(
  id: id,
  studentId: 'student-1',
  subjectId: subjectId,
  subjectName: subjectName ?? subjectId,
  score: percentage,
  total: 100,
  percentage: percentage,
  createdAt: createdAt,
  questionResults: questionResults,
);

QuizQuestionResult _questionResult(
  String id,
  String topic, {
  required bool isCorrect,
  String? subjectId,
  String? subjectName,
}) => QuizQuestionResult(
  questionId: id,
  topic: topic,
  isCorrect: isCorrect,
  subjectId: subjectId,
  subjectName: subjectName,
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
    expect(pending.questionResults, isEmpty);
  });

  test(
    'QuizAttempt round-trips question results and accepts legacy attempts',
    () {
      final attempt = _attempt(
        id: 'attempt-results',
        subjectId: 'oop',
        percentage: 50,
        questionResults: [
          _questionResult(
            'q1',
            'Encapsulation',
            isCorrect: false,
            subjectId: 'oop',
            subjectName: 'OOP',
          ),
        ],
      );
      final restored = QuizAttempt.fromMap(attempt.toMap());
      expect(restored.questionResults, hasLength(1));
      expect(restored.questionResults.single.questionId, 'q1');
      expect(restored.questionResults.single.isCorrect, isFalse);
      expect(restored.questionResults.single.subjectId, 'oop');

      final legacyMap = attempt.toMap()..remove('questionResults');
      expect(QuizAttempt.fromMap(legacyMap).questionResults, isEmpty);
    },
  );

  group('calculateWeakTopics', () {
    test('returns no topics when there is no attempt data', () {
      expect(calculateWeakTopics(const []), isEmpty);
    });

    test('ignores legacy attempts without per-question results', () {
      final legacyAttempt = _attempt(
        id: 'legacy',
        subjectId: 'oop',
        percentage: 20,
      );
      expect(calculateWeakTopics([legacyAttempt]), isEmpty);
    });

    test('includes a topic with exactly three answers below 60 percent', () {
      final weakTopics = calculateWeakTopics([
        _attempt(
          id: 'exactly-three',
          subjectId: 'oop',
          subjectName: 'OOP',
          percentage: 33,
          questionResults: [
            _questionResult('q1', 'Inheritance', isCorrect: false),
            _questionResult('q2', 'Inheritance', isCorrect: true),
            _questionResult('q3', 'Inheritance', isCorrect: false),
          ],
        ),
      ]);

      expect(weakTopics, hasLength(1));
      expect(weakTopics.single.answeredCount, 3);
      expect(weakTopics.single.correctCount, 1);
      expect(weakTopics.single.accuracyPercentage, 33);
    });

    test(
      'aggregates mixed answers across attempts and excludes 60 percent',
      () {
        final weakTopics = calculateWeakTopics([
          _attempt(
            id: 'first',
            subjectId: 'oop',
            subjectName: 'OOP',
            percentage: 50,
            questionResults: [
              _questionResult('a1', 'Inheritance', isCorrect: false),
              _questionResult('a2', 'Inheritance', isCorrect: true),
              _questionResult('b1', 'Polymorphism', isCorrect: false),
              _questionResult('b2', 'Polymorphism', isCorrect: false),
            ],
          ),
          _attempt(
            id: 'second',
            subjectId: 'oop',
            subjectName: 'OOP',
            percentage: 70,
            questionResults: [
              _questionResult('a3', 'Inheritance', isCorrect: false),
              _questionResult('a4', 'Inheritance', isCorrect: false),
              _questionResult('a5', 'Inheritance', isCorrect: true),
              _questionResult('b3', 'Polymorphism', isCorrect: true),
              _questionResult('b4', 'Polymorphism', isCorrect: true),
              _questionResult('c1', 'Abstraction', isCorrect: true),
              _questionResult('c2', 'Abstraction', isCorrect: true),
              _questionResult('c3', 'Abstraction', isCorrect: true),
              _questionResult('c4', 'Abstraction', isCorrect: false),
              _questionResult('c5', 'Abstraction', isCorrect: false),
            ],
          ),
        ]);

        expect(weakTopics.map((topic) => topic.topic), [
          'Inheritance',
          'Polymorphism',
        ]);
        expect(weakTopics.map((topic) => topic.accuracyPercentage), [40, 50]);
        expect(
          weakTopics.any((topic) => topic.topic == 'Abstraction'),
          isFalse,
        );
      },
    );

    test('breaks equal-accuracy ties by subject then topic name', () {
      final weakTopics = calculateWeakTopics([
        _attempt(
          id: 'ties',
          subjectId: 'oop',
          subjectName: 'OOP',
          percentage: 0,
          questionResults: [
            _questionResult('a1', 'Beta', isCorrect: false),
            _questionResult('a2', 'Beta', isCorrect: true),
            _questionResult('a3', 'Beta', isCorrect: false),
            _questionResult(
              'b1',
              'Alpha',
              isCorrect: false,
              subjectId: 'dbms',
              subjectName: 'DBMS',
            ),
            _questionResult(
              'b2',
              'Alpha',
              isCorrect: true,
              subjectId: 'dbms',
              subjectName: 'DBMS',
            ),
            _questionResult(
              'b3',
              'Alpha',
              isCorrect: false,
              subjectId: 'dbms',
              subjectName: 'DBMS',
            ),
            _questionResult('c1', 'Alpha', isCorrect: false),
            _questionResult('c2', 'Alpha', isCorrect: true),
            _questionResult('c3', 'Alpha', isCorrect: false),
          ],
        ),
      ]);

      expect(weakTopics.map((topic) => '${topic.subjectName}:${topic.topic}'), [
        'DBMS:Alpha',
        'OOP:Alpha',
        'OOP:Beta',
      ]);
    });

    test('attributes mixed-subject weak-topic practice to source subjects', () {
      final summary = calculateProgress([
        _attempt(
          id: 'weak-practice',
          subjectId: 'weak-topics',
          subjectName: 'Weak topics',
          percentage: 50,
          questionResults: [
            _questionResult(
              'q1',
              'Inheritance',
              isCorrect: false,
              subjectId: 'oop',
              subjectName: 'OOP',
            ),
            _questionResult(
              'q2',
              'Inheritance',
              isCorrect: true,
              subjectId: 'oop',
              subjectName: 'OOP',
            ),
            _questionResult(
              'q3',
              'Normalization',
              isCorrect: true,
              subjectId: 'dbms',
              subjectName: 'DBMS',
            ),
            _questionResult(
              'q4',
              'Normalization',
              isCorrect: true,
              subjectId: 'dbms',
              subjectName: 'DBMS',
            ),
          ],
        ),
      ]);

      expect(summary.subjects, hasLength(2));
      expect(
        summary.subjects.map(
          (subject) => '${subject.subjectId}:${subject.averagePercentage}',
        ),
        ['dbms:100', 'oop:50'],
      );
    });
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
