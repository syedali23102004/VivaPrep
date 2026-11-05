import 'package:flutter/material.dart';

class Subject {
  const Subject({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.questionCount,
    this.tint,
    required this.paletteIndex,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final int questionCount;
  final Color? tint;
  final int paletteIndex;
}
