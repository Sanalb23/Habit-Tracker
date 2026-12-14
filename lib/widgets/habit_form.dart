import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:habit_tracker/common/styles/app_colors.dart';
import 'package:habit_tracker/common/styles/app_styles.dart';
import 'package:habit_tracker/common/styles/app_text.dart';
import 'package:habit_tracker/common/styles/habit_icons.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/widgets/habit_reminder_section.dart';

class HabitFormScreen extends StatefulWidget {
  final Habit habit;
  final GlobalKey<FormState> formKey;
  final ValueChanged<Habit> onChanged;
  final Future<bool> Function()? onRequestNotificationPermission;
  final Future<void> Function()? onOpenNotificationSettings;

  const HabitFormScreen({
    super.key,
    required this.habit,
    required this.formKey,
    required this.onChanged,
    this.onRequestNotificationPermission,
    this.onOpenNotificationSettings,
  });

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final nameController = TextEditingController();
  final descController = TextEditingController();

  Column formColumn(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: children,
  );

  @override
  void initState() {
    super.initState();
    nameController.text = widget.habit.name;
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
                Text(
                  'habit_form.name_label'.tr(),
                  style: AppText.secondaryTextStyle,
                ),

                TextFormField(
                  style: AppText.primaryTextStyle,
                  decoration: InputDecoration(
                    hint: Text(
                      'habit_form.name_hint'.tr(),
                      style: AppText.tertiaryTextStyle,
                    ),
                  ),
                  autofocus: true,
                  controller: nameController,
                  onChanged: (value) =>
                      widget.onChanged(widget.habit.copyWith(name: value)),
                  validator: (value) => value == null || value.isEmpty
                      ? 'habit_form.name_required'.tr()
                      : null,
                ),
              ]),

              formColumn([
                Text(
                  'habit_form.description_label'.tr(),
                  style: AppText.secondaryTextStyle,
                ),

                TextFormField(
                  style: AppText.primaryTextStyle,
                  decoration: InputDecoration(
                    hint: Text(
                      'habit_form.description_hint'.tr(),
                      style: AppText.tertiaryTextStyle,
                    ),
                  ),
                  controller: descController,
                  onChanged: (value) => widget.onChanged(
                    widget.habit.copyWith(description: value),
                  ),
                ),
              ]),

              formColumn([
                Row(
                  children: [
                    Text(
                      'habit_form.weekly_goal'.tr(),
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
                            color: AppColors.brandSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                          text: widget.habit.goalPerWeek.toString(),
                          children: [
                            TextSpan(
                              text: 'habit.days_per_week_unit'.plural(
                                widget.habit.goalPerWeek,
                              ),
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
                  value: widget.habit.goalPerWeek.toDouble(),
                  onChanged: (value) => widget.onChanged(
                    widget.habit.copyWith(goalPerWeek: value.toInt()),
                  ),
                  divisions: 7,
                  min: 1,
                  max: 7,
                  //label: sliderVal.toInt().toString(),
                ),
              ]),

              formColumn([
                Text(
                  'habit_form.color'.tr(),
                  style: AppText.secondaryTextStyle,
                ),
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
                  onchanged: (value) => widget.onChanged(
                    widget.habit.copyWith(colorSelected: value),
                  ),
                ),
              ]),

              formColumn([
                Text('habit_form.icon'.tr(), style: AppText.secondaryTextStyle),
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
                  onchanged: (value) => widget.onChanged(
                    widget.habit.copyWith(iconSelected: value),
                  ),
                ),
              ]),

              HabitReminderSection(
                reminder: widget.habit.reminder,
                accentColor: AppColors.habitColors[widget.habit.colorSelected],
                onRequestPermission: widget.onRequestNotificationPermission,
                onOpenNotificationSettings: widget.onOpenNotificationSettings,
                onChanged: (updatedReminder) => widget.onChanged(
                  widget.habit.copyWith(reminder: updatedReminder),
                ),
              ),

              const SizedBox(height: 72),
            ],
          ),
        ),
      ),
    );
  }
}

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
