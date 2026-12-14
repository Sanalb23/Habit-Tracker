import 'dart:async';
import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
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
import 'package:habit_tracker/providers/notification_provider.dart';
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
    context.locale;
    final String? userName = ref.watch(
      userProvider.select((user) => user.userName),
    );
    final bool userNameNullOrEmpty = userName == null || userName.isEmpty;

    return Row(
      children: [
        if (userNameNullOrEmpty) ...{
          Text('home.hello_empty'.tr(), style: AppText.titleTextStyle),
        } else ...[
          Text('home.hello_prefix'.tr(), style: AppText.titleTextStyle),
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
          Text('home.hello_suffix'.tr(), style: AppText.titleTextStyle),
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
        title: Text('home.enter_name'.tr(), style: AppText.titleTextStyle),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('common.cancel'.tr(), style: AppText.tertiaryTextStyle),
          ),
          TextButton(
            onPressed: () {
              ref.read(userProvider.notifier).updateName(textController.text);
              Navigator.of(context).pop();
            },
            child: Text(
              'common.ok'.tr(),
              style: const TextStyle(color: AppColors.brandSecondary),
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

  Future<void> _selectLocale(
    BuildContext context,
    WidgetRef ref,
    Locale locale,
  ) async {
    final currentLocale = context.locale;
    Navigator.of(context).pop();
    if (currentLocale == locale) return;

    await context.setLocale(locale);
    unawaited(
      ref
          .read(notificationRepositoryProvider)
          .syncAllHabitReminders(ref.read(habitsListProvider)),
    );
  }

  void showLanguageDialog(BuildContext context, WidgetRef ref) {
    final currentLocale = context.locale;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('home.select_language'.tr(), style: AppText.titleTextStyle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageOptionTile(
              label: 'home.english'.tr(),
              selected: currentLocale.languageCode == 'en',
              onTap: () =>
                  _selectLocale(dialogContext, ref, const Locale('en')),
            ),
            const SizedBox(height: 8),
            _LanguageOptionTile(
              label: 'home.spanish'.tr(),
              selected: currentLocale.languageCode == 'es',
              onTap: () =>
                  _selectLocale(dialogContext, ref, const Locale('es')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('common.cancel'.tr(), style: AppText.tertiaryTextStyle),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    context.locale;
    return PopupMenuButton(
      tooltip: 'home.options'.tr(),
      onSelected: (value) {
        switch (value) {
          case 'change_name':
            showChangeNameDialog(context, ref);
            break;
          case 'change_language':
            showLanguageDialog(context, ref);
            break;
        }
      },
      itemBuilder: (context) => <PopupMenuEntry<String>>[
        PopupMenuItem(
          value: 'change_name',
          child: Row(
            spacing: AppStyles.padding,
            children: [
              const Icon(Icons.edit, color: AppColors.textSecondary),
              Text(
                'home.change_name'.tr(),
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'change_language',
          child: Row(
            spacing: AppStyles.padding,
            children: [
              const Icon(Icons.language, color: AppColors.textSecondary),
              Text(
                'home.language'.tr(),
                style: const TextStyle(color: AppColors.textSecondary),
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
    context.locale;
    final List<dynamic> habitKeys = ref.watch(habitsListProvider).keys.toList();

    final hasSeenTutorial = ref.read(userProvider).hasSeenTutorial;

    return habitKeys.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'home.empty_title'.tr(),
                  style: AppText.secondaryTextStyle,
                ),
                Text(
                  'home.empty_subtitle'.tr(),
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
    context.locale;
    return FeaturesTour(
      controller: _tourController,
      index: 0,
      childConfig: _childConfig,
      introduce: Text('tour.tap_details'.tr(), style: AppText.primaryTextStyle),
      child: FeaturesTour(
        controller: _tourController,
        index: 1,
        childConfig: _childConfig,
        introduce: Text(
          'tour.long_press'.tr(),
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
            introduce: Text(
              'tour.tap_check'.tr(),
              style: AppText.primaryTextStyle,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.buttonSplash : AppColors.background,
      borderRadius: BorderRadius.circular(AppStyles.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppStyles.radius),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppStyles.radius),
            border: Border.all(
              color: selected ? AppColors.brandSecondary : AppColors.borders,
            ),
          ),
          child: Row(
            children: [
              Text(label, style: AppText.primaryTextStyle),
              const Spacer(),
              if (selected)
                const Icon(Icons.check, color: AppColors.brandSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
