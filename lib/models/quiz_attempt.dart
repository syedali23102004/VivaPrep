import 'package:cloud_firestore/cloud_firestore.dart';

class QuizAttempt {
  const QuizAttempt({
    required this.id,
    required this.studentId,
    required this.subjectId,
    required this.subjectName,
    required this.score,
    required this.total,
    required this.percentage,
    required this.createdAt,
    this.questionResults = const [],
  });

  final String id;
  final String studentId;
  final String subjectId;
  final String subjectName;
  final int score;
  final int total;
  final int percentage;
  final DateTime? createdAt;
  final List<QuizQuestionResult> questionResults;

  Map<String, dynamic> toMap() => {
    'id': id,
    'studentId': studentId,
    'subjectId': subjectId,
    'subjectName': subjectName,
    'score': score,
    'total': total,
    'percentage': percentage,
    'createdAt': createdAt == null ? null : Timestamp.fromDate(createdAt!),
    if (questionResults.isNotEmpty)
      'questionResults': questionResults
          .map((result) => result.toMap())
          .toList(),
  };

  factory QuizAttempt.fromMap(Map<String, dynamic> map) {
    final timestamp = map['createdAt'];
    final rawQuestionResults = map['questionResults'];
    final questionResults = switch (rawQuestionResults) {
      null => const <QuizQuestionResult>[],
      List values =>
        values
            .map((value) {
              if (value is! Map) {
                throw const FormatException(
                  'Quiz attempt question result is invalid.',
                );
              }
              return QuizQuestionResult.fromMap(
                Map<String, dynamic>.from(value),
              );
            })
            .toList(growable: false),
      _ => throw const FormatException(
        'Quiz attempt question results are invalid.',
      ),
    };
    return QuizAttempt(
      id: _requiredString(map, 'id'),
      studentId: _requiredString(map, 'studentId'),
      subjectId: _requiredString(map, 'subjectId'),
      subjectName: _requiredString(map, 'subjectName'),
      score: _requiredInt(map, 'score'),
      total: _requiredInt(map, 'total'),
      percentage: _requiredInt(map, 'percentage'),
      createdAt: switch (timestamp) {
        Timestamp value => value.toDate(),
        DateTime value => value,
        _ => null,
      },
      questionResults: questionResults,
    );
  }
}

class QuizQuestionResult {
  const QuizQuestionResult({
    required this.questionId,
    required this.topic,
    required this.isCorrect,
    this.subjectId,
    this.subjectName,
  });

  final String questionId;
  final String topic;
  final bool isCorrect;
  final String? subjectId;
  final String? subjectName;

  Map<String, dynamic> toMap() => {
    'questionId': questionId,
    'topic': topic,
    'isCorrect': isCorrect,
    if (subjectId != null) 'subjectId': subjectId,
    if (subjectName != null) 'subjectName': subjectName,
  };

  factory QuizQuestionResult.fromMap(Map<String, dynamic> map) {
    final questionId = map['questionId'];
    final topic = map['topic'];
    final isCorrect = map['isCorrect'];
    final subjectId = map['subjectId'];
    final subjectName = map['subjectName'];
    if (questionId is! String ||
        questionId.trim().isEmpty ||
        topic is! String ||
        topic.trim().isEmpty ||
        isCorrect is! bool ||
        (subjectId != null && subjectId is! String) ||
        (subjectName != null && subjectName is! String)) {
      throw const FormatException('Quiz attempt question result is invalid.');
    }
    return QuizQuestionResult(
      questionId: questionId,
      topic: topic,
      isCorrect: isCorrect,
      subjectId: subjectId is String ? subjectId : null,
      subjectName: subjectName is String ? subjectName : null,
    );
  }
}

String _requiredString(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Quiz attempt field "$key" is invalid.');
  }
  return value;
}

int _requiredInt(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is! num) {
    throw FormatException('Quiz attempt field "$key" is invalid.');
  }
  final integer = value.toInt();
  if (integer < 0) {
    throw FormatException('Quiz attempt field "$key" is invalid.');
  }
  return integer;
}
