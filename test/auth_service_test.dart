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

      final loggedInWithUsername = await service.login(
        'VIVA_STUDENT',
        'secret7',
      );
      expect(loggedInWithUsername.email, 'viva.student@example.com');

      final loggedInUser = await service.login(
        'VIVA.STUDENT@EXAMPLE.COM',
        'secret7',
      );
      expect(loggedInUser.email, 'viva.student@example.com');

      await expectLater(
        service.login('viva.student@example.com', 'wrong-password'),
        throwsA(
          isA<AuthException>().having(
            (error) => error.message,
            'message',
            'Incorrect username/email or password.',
          ),
        ),
      );
      await expectLater(
        service.login('unknown_user', 'secret7'),
        throwsA(
          isA<AuthException>().having(
            (error) => error.message,
            'message',
            'Incorrect username/email or password.',
          ),
        ),
      );
      expect(await service.isUsernameAvailable('available_name'), isTrue);
      expect(await service.isUsernameAvailable('VIVA_STUDENT'), isFalse);
      await service.sendPasswordReset('viva.student@example.com');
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
