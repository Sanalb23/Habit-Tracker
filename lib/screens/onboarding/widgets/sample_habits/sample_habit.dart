import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/common/styles/utility_widgets.dart';

class SampleHabit extends StatefulWidget {
  final Color iconColor;
  final Widget button;
  const SampleHabit({super.key, required this.iconColor,required this.button});

  @override
  State<SampleHabit> createState() => _SampleHabitState();
}

class _SampleHabitState extends State<SampleHabit>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      height: 80,

      padding: AppStyles.paddingAll,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(
          width: AppStyles.thinBordersWidth,
          color: AppColors.borders,
        ),
        borderRadius: BorderRadius.circular(AppStyles.radius),
      ),

      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: widget.iconColor,
              borderRadius: BorderRadius.circular(AppStyles.radius),
            ),
            child: const Icon(Icons.circle_outlined, color: Colors.white),
          ),
          UtilityWidgets.littleHSeparator,
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Color.fromARGB(40, 255, 255, 255),
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppStyles.radius),
                  ),
                ),

                width: 80,
                height: 10,
              ),

              Container(
                decoration: const BoxDecoration(
                  color: Color.fromARGB(14, 255, 255, 255),
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppStyles.radius),
                  ),
                ),

                width: 60,
                height: 10,
              ),
            ],
          ),
          Spacer(),
          widget.button
        ],
      ),
    );
  }
}
