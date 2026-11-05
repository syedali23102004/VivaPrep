import 'dart:math';

import '../models/question.dart';
import 'questions/data_structures_questions.dart';
import 'questions/oop_questions.dart';
import 'questions/dbms_questions.dart';
import 'questions/operating_systems_questions.dart';
import 'questions/computer_networks_questions.dart';
import 'questions/algorithms_questions.dart';
import 'questions/software_engineering_questions.dart';
import 'questions/artificial_intelligence_questions.dart';
import 'questions/programming_fundamentals_questions.dart';
import 'questions/python_questions.dart';
import 'questions/web_development_questions.dart';
import 'questions/mobile_app_development_questions.dart';
import 'questions/computer_organization_architecture_questions.dart';
import 'questions/discrete_mathematics_questions.dart';
import 'questions/theory_of_automata_questions.dart';
import 'questions/information_security_questions.dart';

const int kQuizLength = 15;

const List<Question> questionBank = [
  ...dataStructuresQuestions,
  ...oopQuestions,
  ...dbmsQuestions,
  ...operatingSystemsQuestions,
  ...computerNetworksQuestions,
  ...algorithmsQuestions,
  ...softwareEngineeringQuestions,
  ...artificialIntelligenceQuestions,
  ...programmingFundamentalsQuestions,
  ...pythonQuestions,
  ...webDevelopmentQuestions,
  ...mobileAppDevelopmentQuestions,
  ...computerOrganizationArchitectureQuestions,
  ...discreteMathematicsQuestions,
  ...theoryOfAutomataQuestions,
  ...informationSecurityQuestions,
];

List<Question> questionsFor(String subjectId) =>
    questionBank.where((question) => question.subjectId == subjectId).toList();

List<Question> shuffledQuestionsFor(String subjectId, {Random? random}) {
  final source = random ?? Random();
  final questions = questionsFor(subjectId)..shuffle(source);
  return questions.map((question) {
    final optionOrder = List<int>.generate(
      question.options.length,
      (index) => index,
    )..shuffle(source);
    return Question(
      id: question.id,
      subjectId: question.subjectId,
      topic: question.topic,
      difficulty: question.difficulty,
      type: question.type,
      text: question.text,
      options: [for (final index in optionOrder) question.options[index]],
      correctIndex: optionOrder.indexOf(question.correctIndex),
      explanation: question.explanation,
    );
  }).toList();
}
