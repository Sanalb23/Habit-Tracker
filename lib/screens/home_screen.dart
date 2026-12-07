import 'dart:math' as math;
import 'package:features_tour/features_tour.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gradient_animation_text/flutter_gradient_animation_text.dart';
import 'package:habit_tracker/common/styles/page_transitions.dart';
import 'package:habit_tracker/common/styles/app_colors.dart';
import 'package:habit_tracker/common/styles/app_styles.dart';
import 'package:habit_tracker/common/styles/app_text.dart';
import 'package:habit_tracker/common/styles/utility_widgets.dart';
import 'package:habit_tracker/providers/user_provider.dart';
import 'package:habit_tracker/screens/new_habit_screen.dart';
import 'package:habit_tracker/widgets/habit_item.dart';
import 'package:habit_tracker/providers/habits_list_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            _NameText(),
            UtilityWidgets.littleHSeparator,
            Icon(Icons.waving_hand_rounded, color: AppColors.textSecondary),
          ],
        ),
        actions: [const _AppBarOptions()],
      ),
      body: SafeArea(
        child: Container(
          padding: AppStyles.paddingAll,
          child: const ItemsListView(),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          final bool showingTutorial =
              ref.read(userProvider).hasSeenTutorial == false &&
              ref.read(habitsListProvider).isNotEmpty;

          if (!showingTutorial) {
            Navigator.push(
              context,
              PageTransitions.sizePageTransition(const NewHabitScreen()),
            );
          }
        },
      ),
    );
  }
}

class _NameText extends ConsumerWidget {
  const _NameText();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? userName = ref.watch(
      userProvider.select((user) => user.userName),
    );
    final bool userNameNullOrEmpty = userName == null || userName.isEmpty;

    return Row(
      children: [
        if (userNameNullOrEmpty) ...{
          const Text("Hello!", style: AppText.titleTextStyle),
        } else ...[
          const Text("Hello, ", style: AppText.titleTextStyle),
          GradientAnimationText(
            key: Key(userName),
            text: Text(userName, style: AppText.titleTextStyle),
            colors: [
              AppColors.textPrimary,
              const Color.fromARGB(255, 163, 218, 243),
              const Color.fromARGB(255, 147, 192, 214),
            ],
            duration: const Duration(seconds: 10),
            transform: const GradientRotation(math.pi / 4),
          ),
          const Text("!", style: AppText.titleTextStyle),
        ],
      ],
    );
  }
}

class _AppBarOptions extends ConsumerWidget {
  const _AppBarOptions();

  void showChangeNameDialog(BuildContext context, WidgetRef ref) {
    final textController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Enter your name", style: AppText.titleTextStyle),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel", style: AppText.tertiaryTextStyle),
          ),
          TextButton(
            onPressed: () {
              ref.read(userProvider.notifier).updateName(textController.text);
              Navigator.of(context).pop();
            },
            child: const Text(
              "OK",
              style: TextStyle(color: AppColors.brandSecondary),
            ),
          ),
        ],
        content: TextField(
          controller: textController,
          decoration: InputDecoration(
            fillColor: const Color.fromARGB(255, 37, 49, 70),
          ),
          style: AppText.primaryTextStyle,
          autofocus: true,
          onSubmitted: (value) {
            ref.read(userProvider.notifier).updateName(value);
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton(
      tooltip: "Options",
      onSelected: (value) {
        switch (value) {
          case 'change_name':
            showChangeNameDialog(context, ref);
            break;
        }
      },
      itemBuilder: (context) => <PopupMenuEntry<String>>[
        const PopupMenuItem(
          value: 'change_name',
          child: Row(
            spacing: AppStyles.padding,
            children: [
              Icon(Icons.edit, color: AppColors.textSecondary),
              Text(
                "Change Name",
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
      icon: const Icon(Icons.settings, color: AppColors.textSecondary),
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.radius),
        side: BorderSide(width: 1, color: AppColors.borders),
      ),
    );
  }
}

class ItemsListView extends ConsumerWidget {
  const ItemsListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<dynamic> habitKeys = ref.watch(habitsListProvider).keys.toList();

    final hasSeenTutorial = ref.read(userProvider).hasSeenTutorial;

    return habitKeys.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "You don't have any habits yet",
                  style: AppText.secondaryTextStyle,
                ),
                Text(
                  "Create your first one when you're ready",
                  style: AppText.tertiaryTextStyle,
                ),
              ],
            ),
          )
        : ListView.separated(
            itemCount: habitKeys.length,
            separatorBuilder: (BuildContext context, int index) {
              return const Divider(
                height: AppStyles.padding / 2,
                color: Colors.transparent,
              );
            },
            itemBuilder: (BuildContext context, int index) {
              return !hasSeenTutorial && habitKeys.isNotEmpty
                  ? _HabitItemTour(habitKey: habitKeys[index])
                  : HabitItem(
                      habitkey: habitKeys[index],
                      key: ValueKey(habitKeys[index]),
                    );
            },
          );
  }
}

class _HabitItemTour extends ConsumerStatefulWidget {
  const _HabitItemTour({required this.habitKey});

  final dynamic habitKey;

  @override
  ConsumerState<_HabitItemTour> createState() => _HabitItemTourState();
}

class _HabitItemTourState extends ConsumerState<_HabitItemTour> {
  final _tourController = FeaturesTourController('HabitTour');

  final _childConfig = ChildConfig(
    zoomScale: 1.01,
    animationDuration: Durations.long4,
    backgroundColor: AppColors.borders,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final userNotifier = ref.read(userProvider.notifier);

      _tourController.start(
        context,
        preDialogConfig: PreDialogConfig(enabled: false),
        onState: (state) {
          switch (state) {
            case TourCompleted _:
              userNotifier.finishTutorial();
              break;
            default:
          }
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FeaturesTour(
      controller: _tourController,
      index: 0,
      childConfig: _childConfig,
      introduce: const Text(
        'Tap the habit to view its details.',
        style: AppText.primaryTextStyle,
      ),
      child: FeaturesTour(
        controller: _tourController,
        index: 1,
        childConfig: _childConfig,
        introduce: const Text(
          'Long press to edit or delete it.',
          style: AppText.primaryTextStyle,
        ),
        child: HabitItem(
          habitkey: widget.habitKey,
          checkButtonTourWrapper: (child) => FeaturesTour(
            controller: _tourController,
            index: 2,
            childConfig: ChildConfig(
              shapeBorder: CircleBorder(),
              backgroundColor: AppColors.borders,
              zoomScale: 1.06,
              animationDuration: Durations.long4,
            ),
            introduce: const Text(
              'Each day you complete a habit, tap the checkmark.',
              style: AppText.primaryTextStyle,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
