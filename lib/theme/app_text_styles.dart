import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const display = TextStyle(
    fontSize: 38,
    height: 1.08,
    fontWeight: FontWeight.w300,
    letterSpacing: -1.5,
    color: AppColors.ink,
  );
  static const heading = TextStyle(
    fontSize: 30,
    height: 1.14,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.8,
    color: AppColors.ink,
  );
  static const title = TextStyle(
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
    color: AppColors.ink,
  );
  static const body = TextStyle(
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );
  static const label = TextStyle(
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
  static const muted = TextStyle(
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.muted,
  );
}
