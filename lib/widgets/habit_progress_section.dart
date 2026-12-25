import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:habit_tracker/common/functions/date_functions.dart';
import 'package:habit_tracker/common/functions/habit_progress_helper.dart';
import 'package:habit_tracker/common/styles/app_colors.dart';
import 'package:habit_tracker/common/styles/app_styles.dart';
import 'package:habit_tracker/common/styles/app_text.dart';

class HabitProgressSection extends StatefulWidget {
  final List<DateTime> completedDates;
  final Color accentColor;
  final DateTime? referenceDate;
  final ValueChanged<DateTime>? onDayTap;

  const HabitProgressSection({
    super.key,
    required this.completedDates,
    required this.accentColor,
    this.referenceDate,
    this.onDayTap,
  });

  @override
  State<HabitProgressSection> createState() => _HabitProgressSectionState();
}

class _HabitProgressSectionState extends State<HabitProgressSection> {
  static const List<String> _weekdayInitialKeys = [
    'weekdays.initial.mon',
    'weekdays.initial.tue',
    'weekdays.initial.wed',
    'weekdays.initial.thu',
    'weekdays.initial.fri',
    'weekdays.initial.sat',
    'weekdays.initial.sun',
  ];

  ProgressPeriod _selectedPeriod = ProgressPeriod.week;
  int _periodOffset = 0;

  DateTime get _today =>
      DateFunctions.normalizeDate(widget.referenceDate ?? DateTime.now());

  void _selectPeriod(ProgressPeriod period) {
    if (_selectedPeriod == period) return;
    setState(() {
      _selectedPeriod = period;
      _periodOffset = 0;
    });
  }

  void _goPrevious() {
    setState(() => _periodOffset -= 1);
  }

  void _goNext() {
    if (_periodOffset >= 0) return;
    setState(() => _periodOffset += 1);
  }

  String? _localeTag(BuildContext context) {
    return EasyLocalization.of(context)?.locale.toLanguageTag();
  }

  DateFormat _dateFormat(String pattern, String? locale) {
    if (locale == null) return DateFormat(pattern);
    try {
      return DateFormat(pattern, locale);
    } catch (_) {
      return DateFormat(pattern);
    }
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  String _formatPeriodLabel(BuildContext context, Set<DateTime> completedDays) {
    final locale = _localeTag(context);
    final today = _today;

    switch (_selectedPeriod) {
      case ProgressPeriod.week:
        final days = HabitProgressHelper.weekDays(
          today,
          weekOffset: _periodOffset,
        );
        final start = days.first;
        final end = days.last;
        final startFmt = _dateFormat('d MMM', locale).format(start);
        final endFmt = start.year != end.year || end.year != today.year
            ? _dateFormat('d MMM y', locale).format(end)
            : _dateFormat('d MMM', locale).format(end);
        return '$startFmt – $endFmt';
      case ProgressPeriod.month:
        final monthDate = HabitProgressHelper.shiftMonth(today, _periodOffset);
        return _capitalize(_dateFormat('MMMM y', locale).format(monthDate));
      case ProgressPeriod.year:
        return '${today.year + _periodOffset}';
      case ProgressPeriod.allTime:
        return 'habit_details.all_time_label'.tr();
    }
  }

  int _countCompletedForPeriod(Set<DateTime> completedDays) {
    final today = _today;

    switch (_selectedPeriod) {
      case ProgressPeriod.week:
        final days = HabitProgressHelper.weekDays(
          today,
          weekOffset: _periodOffset,
        );
        return HabitProgressHelper.countCompletedInRange(
          completedDays,
          days.first,
          days.last,
        );
      case ProgressPeriod.month:
        final monthDate = HabitProgressHelper.shiftMonth(today, _periodOffset);
        final lastDay = DateTime(monthDate.year, monthDate.month + 1, 0);
        return HabitProgressHelper.countCompletedInRange(
          completedDays,
          monthDate,
          lastDay,
        );
      case ProgressPeriod.year:
        final year = today.year + _periodOffset;
        return HabitProgressHelper.countCompletedInRange(
          completedDays,
          DateTime(year, 1, 1),
          DateTime(year, 12, 31),
        );
      case ProgressPeriod.allTime:
        return completedDays.length;
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = _today;
    final completedDays = HabitProgressHelper.normalizeDates(
      widget.completedDates,
    );
    final weekdayLetters = _weekdayInitialKeys.map((key) => key.tr()).toList();
    final periodCount = _countCompletedForPeriod(completedDays);
    final periodLabel = _formatPeriodLabel(context, completedDays);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppStyles.radius),
      ),
      width: double.infinity,
      padding: AppStyles.paddingAll * 1.5,
      child: Column(
        spacing: AppStyles.padding,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'habit_details.progress'.tr(),
                style: AppText.secondaryTextStyle,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppStyles.radius),
                ),
                child: Text(
                  'habit_details.completed_days_count'.plural(periodCount),
                  style: TextStyle(
                    color: periodCount > 0
                        ? widget.accentColor
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          _PeriodSelector(
            selected: _selectedPeriod,
            accentColor: widget.accentColor,
            onSelected: _selectPeriod,
          ),
          _PeriodHeader(
            label: periodLabel,
            showNavigation: _selectedPeriod != ProgressPeriod.allTime,
            canGoNext: _periodOffset < 0,
            onPrevious: _goPrevious,
            onNext: _goNext,
          ),
          _buildPeriodView(
            context: context,
            today: today,
            completedDays: completedDays,
            weekdayLetters: weekdayLetters,
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodView({
    required BuildContext context,
    required DateTime today,
    required Set<DateTime> completedDays,
    required List<String> weekdayLetters,
  }) {
    final locale = _localeTag(context);

    switch (_selectedPeriod) {
      case ProgressPeriod.week:
        final days = HabitProgressHelper.weekDays(
          today,
          weekOffset: _periodOffset,
        );
        return _WeekProgressView(
          days: days,
          weekdayLetters: weekdayLetters,
          completedDays: completedDays,
          today: today,
          accentColor: widget.accentColor,
          onDayTap: widget.onDayTap,
        );
      case ProgressPeriod.month:
        final monthDate = HabitProgressHelper.shiftMonth(today, _periodOffset);
        final gridDays = HabitProgressHelper.monthGridDays(
          monthDate.year,
          monthDate.month,
        );
        return _MonthProgressView(
          gridDays: gridDays,
          weekdayLetters: weekdayLetters,
          completedDays: completedDays,
          today: today,
          accentColor: widget.accentColor,
          onDayTap: widget.onDayTap,
        );
      case ProgressPeriod.year:
        final year = today.year + _periodOffset;
        final weeks = HabitProgressHelper.yearWeeks(year);
        return _HeatmapGridView(
          key: ValueKey('year_$year'),
          weeks: weeks,
          weekdayLetters: weekdayLetters,
          completedDays: completedDays,
          today: today,
          accentColor: widget.accentColor,
          scrollToEnd: _periodOffset == 0,
          showYearInMonthLabels: false,
          monthFormatter: (date) =>
              _capitalize(_dateFormat('MMM', locale).format(date)),
          onDayTap: widget.onDayTap,
        );
      case ProgressPeriod.allTime:
        final weeks = HabitProgressHelper.allTimeWeeks(completedDays, today);
        return _HeatmapGridView(
          key: const ValueKey('all_time'),
          weeks: weeks,
          weekdayLetters: weekdayLetters,
          completedDays: completedDays,
          today: today,
          accentColor: widget.accentColor,
          scrollToEnd: true,
          showYearInMonthLabels: true,
          monthFormatter: (date) =>
              _capitalize(_dateFormat('MMM', locale).format(date)),
          onDayTap: widget.onDayTap,
        );
    }
  }
}

Color _dayStatusColor(DayCompletionStatus status, Color accentColor) {
  switch (status) {
    case DayCompletionStatus.empty:
      return AppColors.background;
    case DayCompletionStatus.completed:
      return accentColor;
    case DayCompletionStatus.today:
      return AppColors.borders;
  }
}

class _PeriodSelector extends StatelessWidget {
  final ProgressPeriod selected;
  final Color accentColor;
  final ValueChanged<ProgressPeriod> onSelected;

  const _PeriodSelector({
    required this.selected,
    required this.accentColor,
    required this.onSelected,
  });

  static const Map<ProgressPeriod, String> _labelKeys = {
    ProgressPeriod.week: 'habit_details.period_week',
    ProgressPeriod.month: 'habit_details.period_month',
    ProgressPeriod.year: 'habit_details.period_year',
    ProgressPeriod.allTime: 'habit_details.period_all_time',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppStyles.radius),
        border: Border.all(
          color: AppColors.borders,
          width: AppStyles.thinBordersWidth,
        ),
      ),
      child: Row(
        children: ProgressPeriod.values.map((period) {
          final isSelected = period == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(period),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: AppStyles.quickAnimationsDuration,
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected ? accentColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppStyles.radius - 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  _labelKeys[period]!.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _PeriodHeader extends StatelessWidget {
  final String label;
  final bool showNavigation;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _PeriodHeader({
    required this.label,
    required this.showNavigation,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    if (!showNavigation) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            label,
            style: AppText.primaryTextStyle.copyWith(fontSize: 14),
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          key: const Key('progress_prev_button'),
          onPressed: onPrevious,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.chevron_left, color: AppColors.textSecondary),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.primaryTextStyle.copyWith(fontSize: 14),
          ),
        ),
        IconButton(
          key: const Key('progress_next_button'),
          onPressed: canGoNext ? onNext : null,
          visualDensity: VisualDensity.compact,
          icon: Icon(
            Icons.chevron_right,
            color: canGoNext ? AppColors.textSecondary : AppColors.borders,
          ),
        ),
      ],
    );
  }
}

class _WeekProgressView extends StatelessWidget {
  final List<DateTime> days;
  final List<String> weekdayLetters;
  final Set<DateTime> completedDays;
  final DateTime today;
  final Color accentColor;
  final ValueChanged<DateTime>? onDayTap;

  const _WeekProgressView({
    required this.days,
    required this.weekdayLetters,
    required this.completedDays,
    required this.today,
    required this.accentColor,
    this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final day = days[i];
        final status = HabitProgressHelper.dayStatus(
          day,
          completedDays: completedDays,
          today: today,
        );
        final isToday = DateFunctions.sameDay(day, today);
        final canTap =
            onDayTap != null &&
            !DateFunctions.normalizeDate(day).isAfter(today);

        return Expanded(
          child: GestureDetector(
            onTap: canTap ? () => onDayTap!(day) : null,
            behavior: HitTestBehavior.opaque,
            child: Column(
              spacing: 6,
              children: [
                Text(weekdayLetters[i], style: AppText.tertiaryTextStyle),
                _WeekDaySquare(
                  status: status,
                  dayNumber: day.day,
                  isToday: isToday,
                  accentColor: accentColor,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _WeekDaySquare extends StatefulWidget {
  final DayCompletionStatus status;
  final int dayNumber;
  final bool isToday;
  final Color accentColor;

  const _WeekDaySquare({
    required this.status,
    required this.dayNumber,
    required this.isToday,
    required this.accentColor,
  });

  @override
  State<_WeekDaySquare> createState() => _WeekDaySquareState();
}

class _WeekDaySquareState extends State<_WeekDaySquare>
    with TickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: Durations.long1,
    );

    if (widget.status == DayCompletionStatus.completed) {
      _shimmerController.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant _WeekDaySquare oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == DayCompletionStatus.completed &&
        oldWidget.status != DayCompletionStatus.completed) {
      _shimmerController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.status == DayCompletionStatus.completed;

    return AnimatedScale(
      scale: isCompleted ? 1.06 : 1.0,
      duration: Durations.medium1,
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        width: 34,
        height: 34,
        duration: AppStyles.quickAnimationsDuration,
        curve: Curves.ease,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppStyles.radius),
          color: _dayStatusColor(widget.status, widget.accentColor),
        ),
        alignment: Alignment.center,
        child: isCompleted
            ? const Icon(Icons.check, color: Colors.white, size: 18)
            : Text(
                '${widget.dayNumber}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: widget.status == DayCompletionStatus.today
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: widget.status == DayCompletionStatus.today
                      ? AppColors.textPrimary
                      : AppColors.textTertiary,
                ),
              ),
      ),
    ).animate(
      autoPlay: false,
      controller: _shimmerController,
      effects: const [ShimmerEffect(color: Colors.white)],
    );
  }
}

class _MonthProgressView extends StatelessWidget {
  final List<DateTime?> gridDays;
  final List<String> weekdayLetters;
  final Set<DateTime> completedDays;
  final DateTime today;
  final Color accentColor;
  final ValueChanged<DateTime>? onDayTap;

  const _MonthProgressView({
    required this.gridDays,
    required this.weekdayLetters,
    required this.completedDays,
    required this.today,
    required this.accentColor,
    this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final weekCount = gridDays.length ~/ 7;

    return Column(
      spacing: 6,
      children: [
        Row(
          children: weekdayLetters
              .map(
                (letter) => Expanded(
                  child: Center(
                    child: Text(
                      letter,
                      style: AppText.tertiaryTextStyle.copyWith(fontSize: 12),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        ...List.generate(weekCount, (weekIndex) {
          final start = weekIndex * 7;
          return Row(
            children: List.generate(7, (dayIndex) {
              final day = gridDays[start + dayIndex];
              if (day == null) {
                return const Expanded(child: SizedBox(height: 32));
              }

              final status = HabitProgressHelper.dayStatus(
                day,
                completedDays: completedDays,
                today: today,
              );
              final canTap =
                  onDayTap != null &&
                  !DateFunctions.normalizeDate(day).isAfter(today);

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GestureDetector(
                    onTap: canTap ? () => onDayTap!(day) : null,
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      height: 32,
                      duration: AppStyles.quickAnimationsDuration,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: _dayStatusColor(status, accentColor),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: status == DayCompletionStatus.empty
                              ? FontWeight.w500
                              : FontWeight.w700,
                          color: status == DayCompletionStatus.completed
                              ? Colors.white
                              : status == DayCompletionStatus.today
                              ? AppColors.textPrimary
                              : AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          );
        }),
      ],
    );
  }
}

class _HeatmapGridView extends StatelessWidget {
  static const double _cellSize = 12;
  static const double _cellGap = 3;
  static const double _headerHeight = 16;

  final List<List<DateTime?>> weeks;
  final List<String> weekdayLetters;
  final Set<DateTime> completedDays;
  final DateTime today;
  final Color accentColor;
  final bool scrollToEnd;
  final bool showYearInMonthLabels;
  final String Function(DateTime date) monthFormatter;
  final ValueChanged<DateTime>? onDayTap;

  const _HeatmapGridView({
    super.key,
    required this.weeks,
    required this.weekdayLetters,
    required this.completedDays,
    required this.today,
    required this.accentColor,
    required this.scrollToEnd,
    required this.showYearInMonthLabels,
    required this.monthFormatter,
    this.onDayTap,
  });

  Map<int, String> _buildMonthLabels() {
    final labels = <int, String>{};
    int? lastMonth;
    int lastLabelCol = -3;

    for (var col = 0; col < weeks.length; col++) {
      DateTime? firstValid;
      for (final day in weeks[col]) {
        if (day != null) {
          firstValid = day;
          break;
        }
      }
      if (firstValid == null) continue;

      DateTime? monthStartDay;
      for (final day in weeks[col]) {
        if (day != null && day.day == 1) {
          monthStartDay = day;
          break;
        }
      }

      final anchor = monthStartDay ?? (col == 0 ? firstValid : null);
      if (anchor == null) continue;

      if (anchor.month != lastMonth && col - lastLabelCol >= 2) {
        final monthText = monthFormatter(anchor);
        final shouldIncludeYear =
            showYearInMonthLabels && (col == 0 || anchor.month == 1);
        final shortYear = '${anchor.year % 100}'.padLeft(2, '0');
        labels[col] = shouldIncludeYear ? "$monthText '$shortYear" : monthText;
        lastMonth = anchor.month;
        lastLabelCol = col;
      }
    }

    return labels;
  }

  @override
  Widget build(BuildContext context) {
    final monthLabels = _buildMonthLabels();
    final colStep = _cellSize + _cellGap;
    final gridWidth = weeks.length * colStep;
    final gridHeight = 7 * _cellSize + 6 * _cellGap;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: _headerHeight + 4, right: 6),
          child: Column(
            spacing: _cellGap,
            children: List.generate(7, (row) {
              return SizedBox(
                height: _cellSize,
                child: Center(
                  child: Text(
                    weekdayLetters[row],
                    style: const TextStyle(
                      fontSize: 9,
                      height: 1,
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: scrollToEnd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: gridWidth,
                  height: _headerHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: monthLabels.entries.map((entry) {
                      return Positioned(
                        left: entry.key * colStep,
                        top: 0,
                        child: Text(
                          entry.value,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textTertiary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: gridHeight,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: _cellGap,
                    children: weeks.map((week) {
                      return Column(
                        spacing: _cellGap,
                        children: week.map((day) {
                          if (day == null) {
                            return const SizedBox(
                              width: _cellSize,
                              height: _cellSize,
                            );
                          }

                          final status = HabitProgressHelper.dayStatus(
                            day,
                            completedDays: completedDays,
                            today: today,
                          );
                          final canTap =
                              onDayTap != null &&
                              !DateFunctions.normalizeDate(day).isAfter(today);

                          return GestureDetector(
                            key: ValueKey(
                              'heatmap_cell_${day.year}_${day.month}_${day.day}',
                            ),
                            onTap: canTap ? () => onDayTap!(day) : null,
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              width: _cellSize,
                              height: _cellSize,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                color: _dayStatusColor(status, accentColor),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
