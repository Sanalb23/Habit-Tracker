import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:habit_tracker/common/styles/app_styles.dart';
import 'package:habit_tracker/common/styles/app_text.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/providers/habits_list_provider.dart';
import 'package:habit_tracker/providers/notification_provider.dart';
import 'package:habit_tracker/widgets/habit_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditHabitScreen extends ConsumerStatefulWidget {
  final dynamic habitKey;
  final Function? popBottomSheet;

  const EditHabitScreen({
    super.key,
    required this.habitKey,
    this.popBottomSheet,
  });

  @override
  ConsumerState<EditHabitScreen> createState() => _EditHabitScreenState();
}

class _EditHabitScreenState extends ConsumerState<EditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late Habit _habit;

  @override
  void initState() {
    super.initState();
    _habit = ref.read(habitsListProvider)[widget.habitKey]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('habit.edit_title'.tr(), style: AppText.titleTextStyle),
      ),
      body: Padding(
        padding: AppStyles.paddingAll,
        child: SizedBox.expand(
          child: HabitFormScreen(
            habit: _habit,
            formKey: _formKey,
            onRequestNotificationPermission: () =>
                ref.read(notificationRepositoryProvider).requestPermissions(),
            onOpenNotificationSettings: () => ref
                .read(notificationRepositoryProvider)
                .openNotificationSettings(),
            onChanged: (updatedHabit) => setState(() => _habit = updatedHabit),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            ref
                .read(habitsListProvider.notifier)
                .editHabit(widget.habitKey, _habit);

            if (widget.popBottomSheet != null) {
              widget.popBottomSheet!.call();
            }

            Navigator.pop(context);
          }
        },
        child: const Icon(Icons.save, color: Colors.white),
      ),
    );
  }
}
