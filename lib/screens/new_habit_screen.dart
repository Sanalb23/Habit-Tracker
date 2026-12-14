import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:habit_tracker/common/styles/app_styles.dart';
import 'package:habit_tracker/common/styles/app_text.dart';
import 'package:habit_tracker/features/habit/domain/entities/habit.dart';
import 'package:habit_tracker/providers/habits_list_provider.dart';
import 'package:habit_tracker/providers/notification_provider.dart';
import 'package:habit_tracker/widgets/habit_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NewHabitScreen extends ConsumerStatefulWidget {
  const NewHabitScreen({super.key});

  @override
  ConsumerState<NewHabitScreen> createState() => _NewHabitScreenState();
}

class _NewHabitScreenState extends ConsumerState<NewHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  Habit _habit = const Habit();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('habit.create_title'.tr(), style: AppText.titleTextStyle),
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
            ref.read(habitsListProvider.notifier).addHabit(_habit);
            Navigator.pop(context);
          }
        },
        child: const Icon(Icons.check, color: Colors.white),
      ),
    );
  }
}
