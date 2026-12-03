import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/utils/auth_helpers.dart';

void main() {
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
