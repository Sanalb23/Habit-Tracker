import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habit_tracker/common/styles/app_colors.dart';

class AppText {
  static final TextStyle titleTextStyle = GoogleFonts.roboto(
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontSize: 22,
  );

  static final TextStyle primaryTextStyle = GoogleFonts.roboto(
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    fontSize: 17,
  );

  static final TextStyle secondaryTextStyle = GoogleFonts.roboto(
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    fontSize: 17,
  );

  static final TextStyle tertiaryTextStyle = GoogleFonts.roboto(
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
    fontSize: 15,
  );
}
