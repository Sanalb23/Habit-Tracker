import 'package:animate_gradient/animate_gradient.dart';
import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:widget_mask/widget_mask.dart';

class GoldenAnimatedGradient extends StatelessWidget {
  const GoldenAnimatedGradient({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return WidgetMask(
      childSaveLayer: true,
      blendMode: BlendMode.srcIn,
      mask: AnimateGradient(
        primaryColors: AppColors.goldenGradient,
        secondaryColors: [
          AppColors.goldenGradient[2],
          AppColors.goldenGradient[0],
          AppColors.goldenGradient[1],
        ],
        duration: const Duration(seconds: 2),
      ),
      child: child,
    );
  }
}
