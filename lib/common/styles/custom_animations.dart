import 'package:flutter/cupertino.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';

class CustomAnimations {
  static const quickScale = ScaleEffect(
    begin: Offset(1, 1),
    end: Offset(1.1, 1.1),
    duration: AppStyles.animationsDuration,
    curve: Curves.easeOutBack,
  );
}
