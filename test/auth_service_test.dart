import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/services/auth_service.dart';

void main() {
  test(
    'registered account can log in and rejects duplicate or wrong details',
    () async {
      final service = MockAuthService();

      final registeredUser = await service.register(
        'Viva Student',
        'viva_student',
        'viva.student@example.com',
        'secret7',
        'Student',
      );
      expect(registeredUser.name, 'Viva Student');

      final loggedInUser = await service.login('viva_student', 'secret7');
      expect(loggedInUser.email, 'viva.student@example.com');

      await expectLater(
        service.login('viva_student', 'wrong-password'),
        throwsA(
          isA<AuthException>().having(
            (error) => error.message,
            'message',
            'Incorrect username/email or password.',
          ),
        ),
      );
      await expectLater(
        service.register(
          'Another Student',
          'VIVA_STUDENT',
          'another@example.com',
          'secret7',
          'Student',
        ),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        service.register(
          'Another Student',
          'another_student',
          'VIVA.STUDENT@example.com',
          'secret7',
          'Student',
        ),
        throwsA(isA<AuthException>()),
      );
    },
  );
}
