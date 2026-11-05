import 'dart:math';

const classJoinCodeCharacters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

String generateClassJoinCode({Random? random}) {
  final generator = random ?? Random.secure();
  return List.generate(
    6,
    (_) =>
        classJoinCodeCharacters[generator.nextInt(
          classJoinCodeCharacters.length,
        )],
  ).join();
}

bool isValidClassJoinCode(String value) =>
    RegExp(r'^[A-HJ-NP-Z2-9]{6}$').hasMatch(value);
