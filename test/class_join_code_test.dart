import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/utils/class_join_code.dart';

void main() {
  test('generates six uppercase characters without ambiguous symbols', () {
    final code = generateClassJoinCode(random: Random(17));

    expect(code, hasLength(6));
    expect(isValidClassJoinCode(code), isTrue);
    expect(code, isNot(contains('0')));
    expect(code, isNot(contains('O')));
    expect(code, isNot(contains('1')));
    expect(code, isNot(contains('I')));
  });

  test('accepts only six valid join code characters', () {
    expect(isValidClassJoinCode('ABC234'), isTrue);
    expect(isValidClassJoinCode('abC234'), isFalse);
    expect(isValidClassJoinCode('ABO234'), isFalse);
    expect(isValidClassJoinCode('ABC23'), isFalse);
    expect(isValidClassJoinCode('ABC2345'), isFalse);
  });
}
