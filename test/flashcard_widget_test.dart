import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/models/question.dart';
import 'package:flutter_application_1/models/subject.dart';
import 'package:flutter_application_1/screens/student/flashcard_screen.dart';
import 'package:flutter_application_1/theme/app_theme.dart';

void main() {
  testWidgets(
    'tapping a flashcard reveals the correct answer and explanation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      const subject = Subject(
        id: 'oop',
        name: 'OOP',
        icon: Icons.widgets_rounded,
        color: AppTheme.primary,
        questionCount: 1,
        paletteIndex: 0,
      );
      const question = Question(
        id: 'oop-question-1',
        subjectId: 'oop',
        topic: 'Encapsulation',
        difficulty: 'Easy',
        type: 'MCQ',
        text: 'What does encapsulation do?',
        options: ['Wrong option', 'Correct answer', 'Another wrong option'],
        correctIndex: 1,
        explanation: 'It bundles data and the methods that operate on it.',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const FlashcardScreen(
            subject: subject,
            userId: 'test-student',
            questions: [question],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 / 1'), findsOneWidget);
      expect(find.text('Encapsulation'), findsOneWidget);
      expect(find.text('What does encapsulation do?'), findsOneWidget);
      expect(find.text('Correct answer'), findsNothing);

      await tester.tap(find.text('What does encapsulation do?'));
      await tester.pumpAndSettle();

      expect(find.text('Correct answer'), findsOneWidget);
      expect(
        find.text('It bundles data and the methods that operate on it.'),
        findsOneWidget,
      );
      expect(find.text('Wrong option'), findsNothing);
      expect(find.text('Another wrong option'), findsNothing);
      expect(find.text('I knew it'), findsOneWidget);
      expect(find.text('Still learning'), findsOneWidget);
    },
  );
}
