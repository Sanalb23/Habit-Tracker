import 'dart:async';

import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/screens/onboarding/widgets/check_buttons/sample_habit_check_button.dart';
import 'package:new_habit_tracker/screens/onboarding/widgets/sample_habits/sample_habit.dart';
import 'package:new_habit_tracker/screens/onboarding/widgets/splash_anim.dart';

class SampleHabitTap extends StatefulWidget {
  final int animationInterval;
  final int animationDuration;
  final int habitColor;
  final bool isLongPress;

  const SampleHabitTap({
    super.key,
    required this.animationInterval,
    required this.animationDuration,
    required this.habitColor,
    required this.isLongPress,
  });

  @override
  State<SampleHabitTap> createState() => SampleHabitTapState();
}

class SampleHabitTapState extends State<SampleHabitTap>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;
  late Timer _timer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _colorAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.white.withAlpha(80),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _timer = Timer.periodic(Duration(seconds: widget.animationInterval), (_) {
      _controller.forward(from: 0).whenComplete(() {
        if (widget.isLongPress) {
          Future.delayed(
            const Duration(milliseconds: 800),
            () => _controller.reverse(),
          );
        } else {
          _controller.reverse();
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        SampleHabit(
          iconColor: AppColors.habitColors[widget.habitColor],
          button: SampleHabitCheckButton(),
        ),
        SplashAnim(
          duration: widget.animationDuration,
          interval: widget.animationInterval,
          size: 7,
        ),
        Positioned(
          bottom: -10,

          child: const Icon(
            Icons.touch_app,
            color: AppColors.textPrimary,
            size: 38,
          ),
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppStyles.radius),

                  color: _colorAnimation.value,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
