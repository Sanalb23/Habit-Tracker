import 'dart:async';

import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/screens/onboarding/widgets/splash_anim.dart';

class SampleHabitCheckButtonAnimated extends StatefulWidget {
  const SampleHabitCheckButtonAnimated({super.key});

  @override
  State<SampleHabitCheckButtonAnimated> createState() =>
      _SampleHabitCheckButtonAnimatedState();
}

class _SampleHabitCheckButtonAnimatedState
    extends State<SampleHabitCheckButtonAnimated> {
  final int animationInterval = 2;

  bool active = false;
  late Timer timer;

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(Duration(seconds: animationInterval), (_) {
      setState(() {
        active = !active;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeIn,
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppColors.habitColors[0] : AppColors.background,
          ),
          child: Icon(
            Icons.check,
            color: active ? Colors.white : Colors.transparent,
          ),
        ),
        Positioned(
          bottom: -15,
          right: -10,
          child:const Icon(Icons.touch_app, color: AppColors.textPrimary, size: 38),
        ),
        SplashAnim(duration: 300, interval: animationInterval,size: 3,),
      ],
    );
  }
}
