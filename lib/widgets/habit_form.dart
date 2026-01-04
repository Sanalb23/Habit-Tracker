import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/common/styles/app_text.dart';
import 'package:new_habit_tracker/common/styles/habit_icons.dart';
import 'package:new_habit_tracker/models/habits/habit_model.dart';

class HabitFormScreen extends StatefulWidget {
  final HabitModel habit;
  final GlobalKey<FormState> formKey;
  const HabitFormScreen({
    super.key,
    required this.habit,
    required this.formKey,
  });

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final nameController = TextEditingController();
  final descController = TextEditingController();
  double sliderVal = 1;

  Column formColumn(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: children,
  );

  @override
  void initState() {
    super.initState();
    if (widget.habit.name.isNotEmpty) {
      nameController.text = widget.habit.name;
      sliderVal = widget.habit.goalPerWeek.toDouble();
    }

    descController.text = widget.habit.description;
  }

  @override
  void dispose() {
    nameController.dispose();
    descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Form(
        key: widget.formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppStyles.padding,

            children: [
              formColumn([
                const Text("Name", style: AppText.secondaryTextStyle),

                TextFormField(
                  style: AppText.primaryTextStyle,
                  decoration: InputDecoration(
                    hint: const Text(
                      "Habit name",
                      style: AppText.tertiaryTextStyle,
                    ),
                  ),
                  autofocus: true,
                  controller: nameController,
                  onChanged: (value) => widget.habit.name = value,
                  validator: (value) => value == null || value.isEmpty
                      ? "The name is required"
                      : null,
                ),
              ]),

              formColumn([
                const Text("Description", style: AppText.secondaryTextStyle),

                TextFormField(
                  style: AppText.primaryTextStyle,
                  decoration: InputDecoration(
                    hint: const Text(
                      "Add a short description (optional)",
                      style: AppText.tertiaryTextStyle,
                    ),
                  ),
                  controller: descController,
                  onChanged: (value) => widget.habit.description = value,
                ),
              ]),

              formColumn([
                Row(
                  children: [
                    const Text(
                      "Weekly goal",
                      style: AppText.secondaryTextStyle,
                    ),
                    Spacer(),
                    Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColors.buttonSplash,
                        border: Border.all(color: AppColors.borders),
                        borderRadius: BorderRadius.circular(AppStyles.radius),
                      ),
                      child: Text.rich(
                        TextSpan(
                          style: TextStyle(
                            color: const Color(0xFF6366F1),
                            fontWeight: FontWeight.w700,
                          ),
                          text: sliderVal.toInt().toString(),
                          children: [
                            TextSpan(
                              text: " days/wk",
                              style: TextStyle(color: AppColors.textTertiary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  thumbColor: const Color(0xFF6366F1),
                  activeColor: AppColors.borders,
                  inactiveColor: AppColors.surface,
                  padding: const EdgeInsets.all(0),
                  value: sliderVal,
                  onChanged: (value) => setState(() {
                    sliderVal = value;
                    widget.habit.goalPerWeek = value.toInt();
                  }),
                  divisions: 7,
                  min: 1,
                  max: 7,
                  //label: sliderVal.toInt().toString(),
                ),
              ]),

              formColumn([
                const Text("Color", style: AppText.secondaryTextStyle),
                MultipleSelectorInkWell(
                  list: List.generate(
                    AppColors.habitColors.length,
                    (index) => Icon(
                      Icons.circle,
                      color: AppColors.habitColors[index],
                      size: AppStyles.iconsSize,
                    ),
                  ),
                  selectedValue: widget.habit.colorSelected,
                  onchanged: (value) => setState(() {
                    widget.habit.colorSelected = value;
                  }),
                ),
              ]),

              formColumn([
                const Text("Icon", style: AppText.secondaryTextStyle),
                MultipleSelectorInkWell(
                  list: List.generate(
                    HabitIcons.icons.length,
                    (index) => Icon(
                      HabitIcons.icons[index],
                      color: AppColors.textSecondary,
                      size: AppStyles.iconsSize,
                    ),
                  ),
                  selectedValue: widget.habit.iconSelected,
                  onchanged: (value) => setState(() {
                    widget.habit.iconSelected = value;
                  }),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/*
class MultipleSelector extends StatefulWidget {
  final List<Icon> iconsList;
  final int selectedValue;
  final ValueChanged<int> onchanged;
  const MultipleSelector({
    super.key,
    required this.selectedValue,
    required this.iconsList,
    required this.onchanged,
  });

  @override
  State<MultipleSelector> createState() => _MultipleSelectorState();
}

class _MultipleSelectorState extends State<MultipleSelector> {
  late List<bool> selections;
  @override
  void initState() {
    super.initState();
    selections = List.generate(
      widget.iconsList.length,
      (index) => widget.selectedValue == index ? true : false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ToggleButtons(
      borderColor: AppColors.borders,
      selectedBorderColor: AppColors.borders,
      borderWidth: 1,
      borderRadius: BorderRadius.circular(AppStyles.radius),
      isSelected: selections,
      children: widget.iconsList,
      onPressed: (index) => setState(() {
        selections = List.filled(selections.length, false);

        selections[index] = !selections[index];
        widget.onchanged(index);
      }),
    );
  }
}
*/
class MultipleSelectorInkWell extends StatefulWidget {
  final List<Icon> list;
  final int selectedValue;
  final ValueChanged<int>? onchanged;
  const MultipleSelectorInkWell({
    super.key,
    required this.list,
    required this.selectedValue,
    this.onchanged,
  });

  @override
  State<MultipleSelectorInkWell> createState() =>
      _MultipleSelectorInkWellState();
}

class _MultipleSelectorInkWellState extends State<MultipleSelectorInkWell> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppStyles.radius),
      ),
      child: Wrap(
        children: List.generate(
          widget.list.length,
          (index) => Material(
            color: widget.selectedValue == index
                ? Colors.white12
                : Colors.transparent,
            child: InkWell(
              splashColor: Colors.white12,
              highlightColor: Colors.white10,
              onTap: () => widget.onchanged?.call(index),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(width: 0.5, color: AppColors.borders),
                ),
                width: 50,
                height: 50,
                child: widget.list[index],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
