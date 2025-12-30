
import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';

class SampleField extends StatefulWidget {
  final double width;
  final int alpha;
  const SampleField({super.key, required this.width, required this.alpha});

  @override
  State<SampleField> createState() => _SampleFieldState();
}

class _SampleFieldState extends State<SampleField> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.textTertiary.withAlpha(widget.alpha),
        borderRadius: BorderRadius.all(Radius.circular(AppStyles.radius)),
      ),

      width: widget.width,
      height: 10,
    );
  }
}
