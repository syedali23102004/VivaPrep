import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/class_room.dart';

void main() {
  test('ClassRoom round-trips the class fields', () {
    final createdAt = DateTime.utc(2026, 11, 5, 12);
    final classroom = ClassRoom(
      classId: 'class-1',
      className: 'CS Semester 4',
      subjectId: 'dbms',
      subjectName: 'DBMS',
      teacherId: 'teacher-1',
      teacherName: 'A Teacher',
      joinCode: 'ABC234',
      studentIds: const ['student-1'],
      createdAt: createdAt,
    );

    final restored = ClassRoom.fromMap(classroom.toMap());

    expect(restored.classId, classroom.classId);
    expect(restored.className, classroom.className);
    expect(restored.subjectId, classroom.subjectId);
    expect(restored.subjectName, classroom.subjectName);
    expect(restored.teacherId, classroom.teacherId);
    expect(restored.teacherName, classroom.teacherName);
    expect(restored.joinCode, classroom.joinCode);
    expect(restored.studentIds, classroom.studentIds);
    expect(restored.createdAt.toUtc(), createdAt);
  });

  test('ClassRoom rejects an invalid creation timestamp', () {
    expect(
      () => ClassRoom.fromMap({
        'classId': 'class-1',
        'className': 'Class',
        'subjectId': 'dbms',
        'subjectName': 'DBMS',
        'teacherId': 'teacher-1',
        'teacherName': 'Teacher',
        'joinCode': 'ABC234',
        'studentIds': <String>[],
        'createdAt': DateTime.utc(2026),
      }),
      throwsFormatException,
    );
  });
}
