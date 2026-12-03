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
  });

  final String id;
  final String studentId;
  final String subjectId;
  final String subjectName;
  final int score;
  final int total;
  final int percentage;
  final DateTime? createdAt;

  Map<String, dynamic> toMap() => {
    'id': id,
    'studentId': studentId,
    'subjectId': subjectId,
    'subjectName': subjectName,
    'score': score,
    'total': total,
    'percentage': percentage,
    'createdAt': createdAt == null ? null : Timestamp.fromDate(createdAt!),
  };

  factory QuizAttempt.fromMap(Map<String, dynamic> map) {
    final timestamp = map['createdAt'];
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
