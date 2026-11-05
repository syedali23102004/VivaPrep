import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/class_member.dart';

void main() {
  test('ClassMember round-trips member fields', () {
    final joinedAt = DateTime.utc(2026, 11, 5, 12);
    final member = ClassMember(
      studentId: 'student-1',
      name: 'A Student',
      username: 'student_one',
      joinedAt: joinedAt,
    );

    final restored = ClassMember.fromMap(member.toMap());

    expect(restored.studentId, member.studentId);
    expect(restored.name, member.name);
    expect(restored.username, member.username);
    expect(restored.joinedAt.toUtc(), joinedAt);
  });
}
