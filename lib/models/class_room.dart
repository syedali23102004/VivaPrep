import 'package:cloud_firestore/cloud_firestore.dart';

class ClassRoom {
  const ClassRoom({
    required this.classId,
    required this.className,
    required this.subjectId,
    required this.subjectName,
    required this.teacherId,
    required this.teacherName,
    required this.joinCode,
    required this.studentIds,
    required this.createdAt,
  });

  final String classId;
  final String className;
  final String subjectId;
  final String subjectName;
  final String teacherId;
  final String teacherName;
  final String joinCode;
  final List<String> studentIds;
  final DateTime createdAt;

  factory ClassRoom.fromMap(Map<String, dynamic> map) {
    final createdAt = map['createdAt'];
    if (createdAt is! Timestamp) {
      throw const FormatException('Class creation time is invalid.');
    }
    final studentIds = map['studentIds'];
    if (studentIds is! List || studentIds.any((id) => id is! String)) {
      throw const FormatException('Class student list is invalid.');
    }

    return ClassRoom(
      classId: _requiredString(map, 'classId'),
      className: _requiredString(map, 'className'),
      subjectId: _requiredString(map, 'subjectId'),
      subjectName: _requiredString(map, 'subjectName'),
      teacherId: _requiredString(map, 'teacherId'),
      teacherName: _requiredString(map, 'teacherName'),
      joinCode: _requiredString(map, 'joinCode'),
      studentIds: List<String>.from(studentIds, growable: false),
      createdAt: createdAt.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'classId': classId,
    'className': className,
    'subjectId': subjectId,
    'subjectName': subjectName,
    'teacherId': teacherId,
    'teacherName': teacherName,
    'joinCode': joinCode,
    'studentIds': studentIds,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}

String _requiredString(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Class field "$key" is invalid.');
  }
  return value;
}
