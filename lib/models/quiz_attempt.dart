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
      id: map['id'] as String,
      studentId: map['studentId'] as String,
      subjectId: map['subjectId'] as String,
      subjectName: map['subjectName'] as String,
      score: (map['score'] as num).toInt(),
      total: (map['total'] as num).toInt(),
      percentage: (map['percentage'] as num).toInt(),
      createdAt: switch (timestamp) {
        Timestamp value => value.toDate(),
        DateTime value => value,
        _ => null,
      },
    );
  }
}
