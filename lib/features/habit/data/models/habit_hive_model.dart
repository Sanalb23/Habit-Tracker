import 'package:hive/hive.dart';

part 'habit_hive_model.g.dart';

@HiveType(typeId: 1)
class HabitHiveModel {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String description;

  @HiveField(2)
  final int colorSelected;

  @HiveField(3)
  final int iconSelected;

  @HiveField(4)
  final int goalPerWeek;

  @HiveField(5)
  final List<DateTime> completedDates;

  @HiveField(6, defaultValue: false)
  final bool reminderEnabled;

  @HiveField(7, defaultValue: <int>[])
  final List<int> reminderWeekdays;

  @HiveField(8, defaultValue: 9)
  final int reminderHour;

  @HiveField(9, defaultValue: 0)
  final int reminderMinute;

  HabitHiveModel({
    required this.name,
    required this.description,
    required this.colorSelected,
    required this.iconSelected,
    required this.goalPerWeek,
    required this.completedDates,
    this.reminderEnabled = false,
    this.reminderWeekdays = const <int>[],
    this.reminderHour = 9,
    this.reminderMinute = 0,
  });
}
