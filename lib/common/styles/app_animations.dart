import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';

class AppAnimations {
  static ScaleEffect bounceEffect({double beginScale = 1.0}) {
    return ScaleEffect(
      begin: Offset(beginScale, beginScale),
      end: const Offset(1.2, 1.2),
      duration: AppStyles.mediumAnimationsDuration,
      curve: Curves.easeInOut,
    );
  }
}
