import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';

class AppText {
  static const primaryTextStyle = TextStyle(
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    fontSize: 17,
  );
  static const titleTextStyle = TextStyle(
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    fontSize: 22,
  );

  static const secondaryTextStyle = TextStyle(
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    fontSize: 18,
  );

  static const tertiaryTextStyle = TextStyle(
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
    fontSize: 15,
  );
}
