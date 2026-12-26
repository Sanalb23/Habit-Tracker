import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/common/functions/habit_stats_helper.dart';
import 'package:habit_tracker/common/styles/app_colors.dart';
import 'package:habit_tracker/common/styles/app_styles.dart';
import 'package:habit_tracker/common/styles/app_text.dart';
import 'package:habit_tracker/common/styles/habit_icons.dart';
import 'package:habit_tracker/common/styles/page_transitions.dart';
import 'package:habit_tracker/common/styles/widgets/animated_gradients.dart';
import 'package:habit_tracker/providers/habits_list_provider.dart';
import 'package:habit_tracker/screens/habit_details_screen.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    context.locale;
    final habits = ref.watch(habitsListProvider);
    final now = ref.watch(clockProvider)();
    final summary = HabitStatsHelper.calculate(habits, referenceDate: now);

    return Scaffold(
      appBar: AppBar(
        title: Text('stats.title'.tr(), style: AppText.titleTextStyle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppStyles.paddingAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppStyles.padding,
            children: [
              Row(
                spacing: AppStyles.padding,
                children: [
                  Expanded(
                    child: _CompletedTodayCard(
                      completedToday: summary.completedToday,
                      totalHabits: summary.totalHabits,
                    ),
                  ),
                  Expanded(
                    child: _WeeklyComplianceCard(
                      percent: summary.weeklyCompliancePercent,
                    ),
                  ),
                ],
              ),
              _BestStreakCard(bestStreakWeeks: summary.bestStreakWeeks),
              _HabitPerformanceSection(items: summary.habitPerformances),
            ],
          ),
        ),
      ),
    );
  }
}

BoxDecoration _statsCardDecoration() {
  return BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppStyles.radius * 1.5),
    border: Border.all(
      color: AppColors.borders,
      width: AppStyles.thinBordersWidth * 2,
    ),
  );
}

class _CompletedTodayCard extends StatelessWidget {
  final int completedToday;
  final int totalHabits;

  const _CompletedTodayCard({
    required this.completedToday,
    required this.totalHabits,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _statsCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            spacing: 6,
            children: [
              Icon(
                Icons.check_rounded,
                size: 18,
                color: AppColors.habitColors[4],
              ),
              Expanded(
                child: Text(
                  'stats.completed_today'.tr(),
                  style: AppText.secondaryTextStyle.copyWith(fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$completedToday',
                  style: AppText.titleTextStyle.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: '/$totalHabits',
                  style: AppText.tertiaryTextStyle.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyComplianceCard extends StatelessWidget {
  final int percent;

  const _WeeklyComplianceCard({required this.percent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _statsCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            spacing: 6,
            children: [
              const Icon(
                Icons.trending_up_rounded,
                size: 18,
                color: AppColors.brandSecondary,
              ),
              Expanded(
                child: Text(
                  'stats.weekly_compliance'.tr(),
                  style: AppText.secondaryTextStyle.copyWith(fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Text(
            '$percent%',
            style: AppText.titleTextStyle.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BestStreakCard extends StatelessWidget {
  final int bestStreakWeeks;

  const _BestStreakCard({required this.bestStreakWeeks});

  @override
  Widget build(BuildContext context) {
    final hasStreak = bestStreakWeeks > 0;
    const medalIcon = Icon(
      Icons.workspace_premium_outlined,
      color: Color(0xFFFACC15),
      size: 26,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: _statsCardDecoration(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text(
                'stats.best_streak'.tr().toUpperCase(),
                style: AppText.secondaryTextStyle.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: 6,
                children: [
                  Text(
                    '$bestStreakWeeks',
                    style: AppText.titleTextStyle.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'stats.weeks_short'.plural(bestStreakWeeks),
                    style: AppText.secondaryTextStyle.copyWith(fontSize: 15),
                  ),
                ],
              ),
            ],
          ),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFEAB308).withAlpha(24),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEAB308).withAlpha(64)),
            ),
            alignment: Alignment.center,
            child: hasStreak
                ? const GoldenAnimatedGradient(child: medalIcon)
                : Icon(
                    Icons.workspace_premium_outlined,
                    color: AppColors.textTertiary,
                    size: 26,
                  ),
          ),
        ],
      ),
    );
  }
}

class _HabitPerformanceSection extends StatelessWidget {
  final List<HabitPerformanceItem> items;

  const _HabitPerformanceSection({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _statsCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(
            'stats.habit_performance'.tr().toUpperCase(),
            style: AppText.secondaryTextStyle.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Column(
                  spacing: 4,
                  children: [
                    Text(
                      'stats.empty_title'.tr(),
                      style: AppText.secondaryTextStyle,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      'stats.empty_subtitle'.tr(),
                      style: AppText.tertiaryTextStyle,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              spacing: 16,
              children: items
                  .map(
                    (item) => _HabitPerformanceRow(
                      key: ValueKey('perf_${item.key}'),
                      item: item,
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _HabitPerformanceRow extends StatelessWidget {
  final HabitPerformanceItem item;

  const _HabitPerformanceRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final habit = item.habit;
    final accentColor = AppColors.habitColors[habit.colorSelected];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppStyles.radius),
        onTap: () {
          Navigator.push(
            context,
            PageTransitions.sizePageTransition(
              HabitDetailsScreen(habitKey: item.key),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            spacing: 10,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(AppStyles.radius),
                    ),
                    child: Icon(
                      HabitIcons.icons[habit.iconSelected],
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      habit.name,
                      style: AppText.primaryTextStyle.copyWith(fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${item.thisWeekProgress}/${item.goalPerWeek}',
                    style: AppText.secondaryTextStyle.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _HabitStreakBadge(streak: item.currentStreak),
                ],
              ),
              _HabitProgressBar(
                fraction: item.progressFraction,
                color: accentColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitStreakBadge extends StatelessWidget {
  final int streak;

  const _HabitStreakBadge({required this.streak});

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        const Icon(
          Icons.local_fire_department_outlined,
          color: Colors.blueGrey,
          size: 15,
        ),
        Text(
          '$streak',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ],
    );

    return Container(
      height: 25,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppStyles.radius),
      ),
      alignment: Alignment.center,
      child: streak > 0 ? GoldenAnimatedGradient(child: content) : content,
    );
  }
}

class _HabitProgressBar extends StatelessWidget {
  final double fraction;
  final Color color;

  const _HabitProgressBar({required this.fraction, required this.color});

  @override
  Widget build(BuildContext context) {
    final clamped = fraction.clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: 8,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: AppStyles.mediumAnimationsDuration,
            curve: Curves.easeOutCubic,
            height: 8,
            width: constraints.maxWidth * clamped,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        );
      },
    );
  }
}
