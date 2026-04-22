import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'DMSans', fontSize: 36, fontWeight: FontWeight.w800,
    color: AppColors.textPrimary, letterSpacing: -1.5, height: 1.1,
  );
  static const TextStyle displayMedium = TextStyle(
    fontFamily: 'DMSans', fontSize: 28, fontWeight: FontWeight.w800,
    color: AppColors.textPrimary, letterSpacing: -1.0,
  );
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: 'DMSans', fontSize: 22, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -0.5,
  );
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: 'DMSans', fontSize: 18, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const TextStyle titleLarge = TextStyle(
    fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const TextStyle titleMedium = TextStyle(
    fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.w400,
    color: AppColors.textPrimary, height: 1.5,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, height: 1.5,
  );
  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'DMSans', fontSize: 12, fontWeight: FontWeight.w400,
    color: AppColors.textTertiary, height: 1.4,
  );
  static const TextStyle labelLarge = TextStyle(
    fontFamily: 'DMSans', fontSize: 13, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: 0.5,
  );
  static const TextStyle labelSmall = TextStyle(
    fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.w700,
    color: AppColors.textTertiary, letterSpacing: 1.0,
  );
  static const TextStyle monospace = TextStyle(
    fontFamily: 'SpaceMono', fontSize: 13, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, letterSpacing: 0.5,
  );
  static const TextStyle monospaceBold = TextStyle(
    fontFamily: 'SpaceMono', fontSize: 14, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const TextStyle amountLarge = TextStyle(
    fontFamily: 'DMSans', fontSize: 40, fontWeight: FontWeight.w800,
    color: AppColors.textPrimary, letterSpacing: -2.0,
  );
  static const TextStyle amountMedium = TextStyle(
    fontFamily: 'DMSans', fontSize: 28, fontWeight: FontWeight.w800,
    color: AppColors.textPrimary, letterSpacing: -1.0,
  );
}
