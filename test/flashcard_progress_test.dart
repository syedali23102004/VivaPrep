import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/question.dart';
import 'package:flutter_application_1/utils/flashcard_progress.dart';

Question _question(String id) => Question(
  id: id,
  subjectId: 'oop',
  topic: 'Topic $id',
  difficulty: 'Easy',
  type: 'MCQ',
  text: 'Question $id',
  options: const ['Wrong', 'Correct', 'Wrong 2'],
  correctIndex: 1,
  explanation: 'Explanation $id',
);

void main() {
  test('orders still-learning cards first, then unseen, then known', () {
    final ordered = FlashcardProgress.orderQuestions(
      [_question('known'), _question('new'), _question('learning')],
      const {
        'known': FlashcardStatus.known,
        'learning': FlashcardStatus.stillLearning,
      },
    );

    expect(ordered.map((question) => question.id), [
      'learning',
      'new',
      'known',
    ]);
  });

  test('preference keys are isolated by user, subject, and question', () {
    final first = FlashcardProgress.preferenceKey(
      userId: 'student/1',
      subjectId: 'oop',
      questionId: 'question 1',
    );
    final otherUser = FlashcardProgress.preferenceKey(
      userId: 'student/2',
      subjectId: 'oop',
      questionId: 'question 1',
    );
    final otherSubject = FlashcardProgress.preferenceKey(
      userId: 'student/1',
      subjectId: 'dbms',
      questionId: 'question 1',
    );

    expect(first, isNot(otherUser));
    expect(first, isNot(otherSubject));
    expect(first, contains('student%2F1'));
  });
}
