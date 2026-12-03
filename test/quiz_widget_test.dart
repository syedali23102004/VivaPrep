import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/question.dart';
import 'package:flutter_application_1/models/quiz_attempt.dart';
import 'package:flutter_application_1/models/subject.dart';
import 'package:flutter_application_1/screens/student/quiz_screen.dart';
import 'package:flutter_application_1/theme/app_theme.dart';

Subject get _subject => const Subject(
  id: 'oop',
  name: 'OOP',
  icon: Icons.widgets_rounded,
  color: AppTheme.primary,
  questionCount: 3,
  paletteIndex: 0,
);

List<Question> get _questions => const [
  Question(
    id: 'q1',
    subjectId: 'oop',
    topic: 'Basics',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What is 1 + 1?',
    options: ['1', '2', '3', '4'],
    correctIndex: 1,
    explanation: 'Two.',
  ),
  Question(
    id: 'q2',
    subjectId: 'oop',
    topic: 'Basics',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What is 2 + 2?',
    options: ['2', '3', '4', '5'],
    correctIndex: 2,
    explanation: 'Four.',
  ),
  Question(
    id: 'q3',
    subjectId: 'oop',
    topic: 'Basics',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What is 3 + 3?',
    options: ['3', '5', '6', '7'],
    correctIndex: 2,
    explanation: 'Six.',
  ),
];

void main() {
  testWidgets('selecting an answer locks it and shows feedback', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: QuizScreen(subject: _subject, questions: _questions),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();

    expect(find.text('Not quite'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('answering every question produces a correct result', (
    tester,
  ) async {
    QuizAttempt? savedAttempt;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: QuizScreen(
          subject: _subject,
          questions: _questions,
          saveAttempt: (attempt) async {
            savedAttempt = attempt;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final option in ['2', '4', '6']) {
      await tester.tap(find.text(option));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option == '6' ? 'Finish' : 'Next'));
      await tester.pumpAndSettle();
    }

    expect(find.text('3/3'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('You scored 3/3'), findsOneWidget);
    expect(savedAttempt?.score, 3);
    expect(savedAttempt?.total, 3);
    expect(savedAttempt?.percentage, 100);
    expect(savedAttempt?.questionResults, hasLength(3));
    expect(savedAttempt?.questionResults.map((result) => result.questionId), [
      'q1',
      'q2',
      'q3',
    ]);
    expect(
      savedAttempt?.questionResults.every((result) => result.isCorrect),
      isTrue,
    );
    expect(
      savedAttempt?.questionResults.every(
        (result) => result.subjectId == 'oop' && result.subjectName == 'OOP',
      ),
      isTrue,
    );
  });
}
