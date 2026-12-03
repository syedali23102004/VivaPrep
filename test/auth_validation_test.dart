import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/utils/auth_helpers.dart';

void main() {
  group('AuthValidation.name', () {
    test('rejects empty, whitespace, short, numeric, and oversized names', () {
      expect(AuthValidation.name(''), isNotNull);
      expect(AuthValidation.name('   '), isNotNull);
      expect(AuthValidation.name('A'), isNotNull);
      expect(AuthValidation.name('Ada 2'), isNotNull);
      expect(AuthValidation.name('A' * 101), isNotNull);
    });

    test('accepts short valid names and multi-word names', () {
      expect(AuthValidation.name('Li'), isNull);
      expect(AuthValidation.name('  Ada Lovelace  '), isNull);
    });
  });

  group('AuthValidation.email', () {
    test('rejects empty and invalid email formats', () {
      expect(AuthValidation.email(''), isNotNull);
      expect(AuthValidation.email('student'), isNotNull);
      expect(AuthValidation.email('student@'), isNotNull);
      expect(AuthValidation.email('@college.edu'), isNotNull);
      expect(AuthValidation.email('student@college'), isNotNull);
    });

    test('rejects whitespace and malformed dot patterns', () {
      expect(AuthValidation.email('student name@college.edu'), isNotNull);
      expect(AuthValidation.email('.student@college.edu'), isNotNull);
      expect(AuthValidation.email('student.@college.edu'), isNotNull);
      expect(AuthValidation.email('stu..dent@college.edu'), isNotNull);
    });

    test('accepts valid emails and trims surrounding spaces', () {
      expect(AuthValidation.email('student@college.edu'), isNull);
      expect(AuthValidation.email('  student@college.edu  '), isNull);
      expect(AuthValidation.email("o'hara@college.edu"), isNull);
    });
  });

  group('AuthValidation.username', () {
    test('accepts 3 to 20 letters, numbers, and underscores', () {
      expect(AuthValidation.username('abc'), isNull);
      expect(AuthValidation.username('a_b9'), isNull);
      expect(AuthValidation.username('a' * 20), isNull);
    });

    test('trims whitespace and rejects out-of-range or invalid values', () {
      expect(AuthValidation.username('  abc  '), isNull);
      expect(AuthValidation.username('ab'), isNotNull);
      expect(AuthValidation.username('a' * 21), isNotNull);
      expect(AuthValidation.username('user-name'), isNotNull);
    });
  });

  group('AuthValidation.passwordRules', () {
    test('requires length, uppercase, lowercase, number, and special char', () {
      expect(AuthValidation.passwordRules('Abcdef1!'), everyElement(isTrue));
      expect(AuthValidation.passwordRules('abcdef1!'), [
        true,
        false,
        true,
        true,
        true,
      ]);
    });

    test('a space alone does not satisfy the special-character rule', () {
      expect(AuthValidation.passwordRules('Abcdef1 '), [
        true,
        true,
        true,
        true,
        false,
      ]);
    });
  });
}
