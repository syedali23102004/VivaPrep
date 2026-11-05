import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/data/question_bank.dart';
import 'package:flutter_application_1/data/subjects.dart';

void main() {
  test('all subject banks contain the complete, balanced quiz length', () {
    expect(subjects, hasLength(16));
    const expectedSubjectIds = {
      'data-structures',
      'oop',
      'dbms',
      'operating-systems',
      'computer-networks',
      'algorithms',
      'software-engineering',
      'ai',
      'programming-fundamentals',
      'python-programming',
      'web-development',
      'mobile-app-development',
      'computer-organization-architecture',
      'discrete-mathematics',
      'theory-of-automata',
      'information-security',
    };
    expect(
      subjects.map((subject) => subject.id),
      unorderedEquals(expectedSubjectIds),
    );
    final allQuestionIds = <String>{};
    final allQuestionTexts = <String>{};
    for (final subject in subjects) {
      final questions = questionsFor(subject.id);
      expect(subject.questionCount, questions.length, reason: subject.name);
      expect(questions, hasLength(kQuizLength), reason: subject.name);
      expect(
        questions.where((question) => question.difficulty == 'Easy'),
        hasLength(5),
        reason: subject.name,
      );
      expect(
        questions.where((question) => question.difficulty == 'Medium'),
        hasLength(6),
        reason: subject.name,
      );
      expect(
        questions.where((question) => question.difficulty == 'Hard'),
        hasLength(4),
        reason: subject.name,
      );
      final answerDistribution = List<int>.filled(4, 0);
      final subjectQuestionTexts = <String>{};
      for (final question in questions) {
        expect(allQuestionIds.add(question.id), isTrue, reason: question.id);
        expect(
          subjectQuestionTexts.add(question.text.trim().toLowerCase()),
          isTrue,
          reason: '${subject.name}: ${question.text}',
        );
        expect(
          allQuestionTexts.add(question.text.trim().toLowerCase()),
          isTrue,
          reason: question.text,
        );
        expect(question.type, 'MCQ', reason: question.id);
        expect(question.text.trim(), isNotEmpty, reason: question.id);
        expect(question.options, hasLength(4), reason: question.id);
        expect(
          question.correctIndex,
          inInclusiveRange(0, question.options.length - 1),
          reason: question.id,
        );
        expect(question.options.toSet(), hasLength(4), reason: question.id);
        expect(question.explanation.trim(), isNotEmpty, reason: question.id);
        expect(question.topic.trim(), isNotEmpty, reason: question.id);
        answerDistribution[question.correctIndex]++;
      }
      expect(
        answerDistribution.every((count) => count >= 3 && count <= 4),
        isTrue,
        reason: '${subject.name}: $answerDistribution',
      );

      final shuffled = shuffledQuestionsFor(subject.id, random: Random(1234));
      expect(shuffled, hasLength(kQuizLength), reason: subject.name);
      expect(
        shuffled.map((question) => question.id),
        unorderedEquals(questions.map((question) => question.id)),
        reason: subject.name,
      );
      final nextAttempt = shuffledQuestionsFor(
        subject.id,
        random: Random(5678),
      );
      expect(
        shuffled.map((question) => question.id).toList(),
        isNot(equals(nextAttempt.map((question) => question.id).toList())),
        reason: '${subject.name}: each attempt gets a new question order',
      );
      final originalById = {
        for (final question in questions) question.id: question,
      };
      var atLeastOneOptionOrderChanged = false;
      for (final question in shuffled) {
        final original = originalById[question.id]!;
        expect(question.options, hasLength(4), reason: question.id);
        expect(question.options.toSet(), hasLength(4), reason: question.id);
        if (question.options.asMap().entries.any(
          (entry) => entry.value != original.options[entry.key],
        )) {
          atLeastOneOptionOrderChanged = true;
        }
        expect(
          question.options[question.correctIndex],
          original.options[original.correctIndex],
          reason: question.id,
        );
      }
      expect(atLeastOneOptionOrderChanged, isTrue, reason: subject.name);
    }
    expect(questionBank, hasLength(kQuizLength * subjects.length));
  });
}
