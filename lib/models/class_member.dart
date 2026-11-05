import 'package:cloud_firestore/cloud_firestore.dart';

class ClassMember {
  const ClassMember({
    required this.studentId,
    required this.name,
    required this.username,
    required this.joinedAt,
  });

  final String studentId;
  final String name;
  final String username;
  final DateTime joinedAt;

  factory ClassMember.fromMap(Map<String, dynamic> map) {
    final joinedAt = map['joinedAt'];
    if (joinedAt is! Timestamp) {
      throw const FormatException('Student join time is invalid.');
    }
    return ClassMember(
      studentId: _requiredString(map, 'studentId'),
      name: _requiredString(map, 'name'),
      username: map['username'] is String ? map['username'] as String : '',
      joinedAt: joinedAt.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'studentId': studentId,
    'name': name,
    'username': username,
    'joinedAt': Timestamp.fromDate(joinedAt),
  };
}

String _requiredString(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Class member field "$key" is invalid.');
  }
  return value;
}
