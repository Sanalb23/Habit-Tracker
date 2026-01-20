import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF0F172A);
  static const surface = Color(0xFF1E293B);
  static const borders = Color(0xFF334155);

  static const textPrimary = Color(0xFFF1F5F9);
  static const textSecondary = Color(0XFF94A3B8);
  static const textTertiary = Color(0xFF64748B);

  static const brandPrimary = Color(0xFF4F46E5);
  static const brandSecondary = Color(0xFF6366F1);

  static const brandGradient1 = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFFA855F7)],
  );
  static final buttonSplash = brandPrimary.withAlpha(10);
  static final buttonSelected = brandPrimary.withAlpha(40);

  static const List<Color> habitColors = [
    Color(0xFF60A5FA),
    Color(0xFFFB923C),
    Color(0xFFF87171),
    Color(0xFF8762F3),
    Color(0xFF34D399),
    Color(0xFFF472B6),
  ];
  static const List<Color> goldenGradient = [
    Color.fromARGB(255, 255, 239, 197),
    Color.fromARGB(255, 255, 225, 115),
    Color.fromARGB(255, 255, 218, 85),
  ];
}
