import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:habit_tracker/common/styles/app_colors.dart';
import 'package:habit_tracker/common/styles/app_styles.dart';
import 'package:habit_tracker/common/styles/app_text.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit_reminder.dart';

class HabitReminderSection extends StatefulWidget {
  final HabitReminder reminder;
  final Color accentColor;
  final ValueChanged<HabitReminder> onChanged;
  final Future<bool> Function()? onRequestPermission;
  final Future<void> Function()? onOpenNotificationSettings;

  const HabitReminderSection({
    super.key,
    required this.reminder,
    required this.accentColor,
    required this.onChanged,
    this.onRequestPermission,
    this.onOpenNotificationSettings,
  });

  @override
  State<HabitReminderSection> createState() => _HabitReminderSectionState();
}

class _HabitReminderSectionState extends State<HabitReminderSection> {
  static const Map<int, String> _weekdayShortLabelKeys = {
    DateTime.monday: 'weekdays.initial.mon',
    DateTime.tuesday: 'weekdays.initial.tue',
    DateTime.wednesday: 'weekdays.initial.wed',
    DateTime.thursday: 'weekdays.initial.thu',
    DateTime.friday: 'weekdays.initial.fri',
    DateTime.saturday: 'weekdays.initial.sat',
    DateTime.sunday: 'weekdays.initial.sun',
  };

  static const List<int> _allWeekdays = [
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
    DateTime.sunday,
  ];

  late final TapGestureRecognizer _openSettingsRecognizer;
  bool _isRequestingPermission = false;

  @override
  void initState() {
    super.initState();
    _openSettingsRecognizer = TapGestureRecognizer()
      ..onTap = _handleOpenSettings;
  }

  @override
  void dispose() {
    _openSettingsRecognizer.dispose();
    super.dispose();
  }

  void _handleOpenSettings() {
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    widget.onOpenNotificationSettings?.call();
  }

  Future<void> _handleToggle(BuildContext context, bool enabled) async {
    if (!enabled) {
      widget.onChanged(widget.reminder.copyWith(enabled: false));
      return;
    }

    if (_isRequestingPermission) return;

    if (widget.onRequestPermission != null) {
      setState(() => _isRequestingPermission = true);
      bool granted = false;
      try {
        granted = await widget.onRequestPermission!();
      } finally {
        if (mounted) {
          setState(() => _isRequestingPermission = false);
        }
      }

      if (!granted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text.rich(
                TextSpan(
                  style: AppText.primaryTextStyle.copyWith(fontSize: 14),
                  text: 'reminders.permission_disabled'.tr(),
                  children: [
                    TextSpan(
                      text: 'reminders.open_settings'.tr(),
                      style: TextStyle(
                        color: widget.accentColor,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                        decorationColor: widget.accentColor,
                      ),
                      recognizer: widget.onOpenNotificationSettings != null
                          ? _openSettingsRecognizer
                          : null,
                    ),
                  ],
                ),
              ),
              backgroundColor: AppColors.surface,
            ),
          );
        }
        return;
      }
    }

    final nextWeekdays = widget.reminder.weekdays.isEmpty
        ? _allWeekdays
        : widget.reminder.weekdays;

    widget.onChanged(
      widget.reminder.copyWith(enabled: true, weekdays: nextWeekdays),
    );
  }

  void _toggleWeekday(int weekday) {
    final updated = List<int>.from(widget.reminder.weekdays);
    if (updated.contains(weekday)) {
      updated.remove(weekday);
    } else {
      updated.add(weekday);
    }
    updated.sort();
    widget.onChanged(widget.reminder.copyWith(weekdays: updated));
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: widget.reminder.hour,
        minute: widget.reminder.minute,
      ),
    );
    if (picked == null) return;

    widget.onChanged(
      widget.reminder.copyWith(hour: picked.hour, minute: picked.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reminder = widget.reminder;
    final accentColor = widget.accentColor;
    final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: reminder.hour, minute: reminder.minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

    return FormField<HabitReminder>(
      initialValue: reminder,
      validator: (_) {
        if (reminder.enabled && reminder.sortedWeekdays.isEmpty) {
          return 'reminders.select_one_day'.tr();
        }
        return null;
      },
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text('reminders.title'.tr(), style: AppText.secondaryTextStyle),
            Container(
              padding: AppStyles.paddingAll,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppStyles.radius),
                border: Border.all(
                  color: field.hasError
                      ? Theme.of(context).colorScheme.error
                      : AppColors.borders,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppStyles.padding,
                children: [
                  Row(
                    children: [
                      Icon(
                        reminder.enabled
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_off_outlined,
                        color: reminder.enabled
                            ? accentColor
                            : AppColors.textTertiary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'reminders.title'.tr(),
                              style: AppText.primaryTextStyle,
                            ),
                            Text(
                              'reminders.subtitle'.tr(),
                              style: AppText.tertiaryTextStyle.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: reminder.enabled,
                        activeThumbColor: Colors.white,
                        activeTrackColor: accentColor,
                        inactiveThumbColor: AppColors.textSecondary,
                        inactiveTrackColor: AppColors.background,
                        onChanged: _isRequestingPermission
                            ? null
                            : (value) => _handleToggle(context, value),
                      ),
                    ],
                  ),
                  if (reminder.enabled) ...[
                    const Divider(color: AppColors.borders, height: 1),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Text(
                          'reminders.repeat_on'.tr(),
                          style: AppText.tertiaryTextStyle,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: _allWeekdays.map((weekday) {
                            final selected = reminder.hasWeekday(weekday);
                            return _WeekdayButton(
                              label: _weekdayShortLabelKeys[weekday]!.tr(),
                              selected: selected,
                              accentColor: accentColor,
                              onTap: () => _toggleWeekday(weekday),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(AppStyles.radius),
                      onTap: () => _pickTime(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(AppStyles.radius),
                          border: Border.all(color: AppColors.borders),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 20,
                              color: accentColor,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'reminders.time'.tr(),
                              style: AppText.secondaryTextStyle,
                            ),
                            const Spacer(),
                            Text(
                              formattedTime,
                              style: AppText.primaryTextStyle.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  field.errorText!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _WeekdayButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  const _WeekdayButton({
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? accentColor : AppColors.background,
      shape: CircleBorder(
        side: BorderSide(
          color: selected ? accentColor : AppColors.borders,
          width: 1,
        ),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Center(
            child: Text(
              label,
              style: AppText.primaryTextStyle.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
