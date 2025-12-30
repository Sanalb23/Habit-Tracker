import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_styles.dart';
import 'package:new_habit_tracker/common/styles/app_text.dart';
import 'package:new_habit_tracker/common/styles/utility_widgets.dart';
import 'package:new_habit_tracker/providers/user_provider.dart';
import 'package:new_habit_tracker/screens/main/home_screen.dart';
import 'package:new_habit_tracker/screens/onboarding/widgets/sample_field.dart';
import 'package:new_habit_tracker/screens/onboarding/widgets/sample_habits/sample_habit.dart';
import 'package:new_habit_tracker/screens/onboarding/widgets/sample_habits/sample_habit_tap.dart';
import 'package:new_habit_tracker/screens/onboarding/widgets/check_buttons/sample_habit_check_button_anim.dart';
import 'package:new_habit_tracker/screens/onboarding/widgets/splash_anim.dart';
import 'package:new_habit_tracker/test/test_screen.dart';
import 'package:provider/provider.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final pageViewController = PageController(initialPage: 0);
  int currentPage = 0;

  @override
  Widget build(BuildContext context) {
    void goToHomeScreen() {
      context.read<UserProvider>().finishFirstLaunch();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    }

    final pagesList = [
      const TestScreen(),
      const Page1(),
      const Page2(),
      const Page3(),
      const Page4(),
      const Page5(),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: currentPage > 0
                        ? () => pageViewController.previousPage(
                            duration: Durations.medium2,
                            curve: Curves.fastOutSlowIn,
                          )
                        : null,
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: currentPage > 0
                          ? AppColors.textSecondary
                          : Colors.transparent,
                      size: AppStyles.iconsSize,
                    ),
                  ),
                  Spacer(),
                  TextButton(
                    onPressed: () => goToHomeScreen(),
                    child: const Text(
                      "Skip",
                      style: AppText.secondaryTextStyle,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView(
                  onPageChanged: (value) => setState(() {
                    currentPage = value;
                  }),

                  controller: pageViewController,
                  scrollDirection: Axis.horizontal,

                  children: pagesList,
                ),
              ),
              SizedBox(
                height: 60,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: currentPage < pagesList.length - 1
                      ? () => pageViewController.nextPage(
                          duration: Durations.medium2,
                          curve: Curves.fastOutSlowIn,
                        )
                      : () => goToHomeScreen(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      Text(
                        currentPage < pagesList.length - 1
                            ? "Continue"
                            : "Get started",
                        style: AppText.titleTextStyle,
                      ),

                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: currentPage < pagesList.length - 1
                            ? Icon(
                                Icons.navigate_next_rounded,
                                color: Colors.white,
                                size: 30,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Page1 extends StatefulWidget {
  const Page1({super.key});

  @override
  State<Page1> createState() => _Page1State();
}

class _Page1State extends State<Page1> {
  late final FocusNode _nameFocus;

  @override
  void initState() {
    super.initState();
    _nameFocus = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _nameFocus.requestFocus(),
    );
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Hello!", style: AppText.titleTextStyle),
        UtilityWidgets.littleVSeparator,
        const Text(
          "What should we call you?",
          style: AppText.secondaryTextStyle,
          textAlign: TextAlign.center,
        ),
        UtilityWidgets.mediumVSeparator,
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 450),
          child: TextField(
            focusNode: _nameFocus,
            style: const TextStyle(color: AppColors.textPrimary),
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              hint: Center(
                child: Text(
                  "Your name (Optional)",
                  style: AppText.secondaryTextStyle,
                ),
              ),
            ),
            onChanged: (value) =>
                context.read<UserProvider>().updateName(value),
          ),
        ),
      ],
    );
  }
}

class Page2 extends StatelessWidget {
  const Page2({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          alignment: AlignmentGeometry.bottomRight,
          clipBehavior: Clip.none,

          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(
                  width: AppStyles.thinBordersWidth,
                  color: AppColors.textTertiary,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
                borderRadius: BorderRadius.circular(AppStyles.radius),
              ),
              child: Padding(
                padding: AppStyles.paddingAll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 9,
                  children: [
                    SampleField(width: 70, alpha: 120),
                    SampleField(width: 45, alpha: 120),
                    SampleField(width: 63, alpha: 120),
                    SampleField(width: 48, alpha: 120),
                    SampleField(width: 59, alpha: 120),
                  ],
                ),
              ),
            ),
            const Positioned(
              bottom: -20,
              right: -20,
              child: SampleAddHabitButton() /* FloatingActionButton(
                onPressed: null,
                child: Icon(Icons.add),
              ),*/,
            ),
          ],
        ),
        const SizedBox(height: 30),
        const Text(
          "Create new habits",
          style: AppText.titleTextStyle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        const Text.rich(
          style: AppText.secondaryTextStyle,
          textAlign: TextAlign.center,

          TextSpan(
            text: "Tap the",
            children: [
              TextSpan(
                text: " +",
                style: TextStyle(
                  color: Colors.cyan,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
              TextSpan(text: " button to start tracking your daily goals."),
            ],
          ),
        ),
      ],
    );
  }
}

class Page3 extends StatelessWidget {
  const Page3({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Column(
          children: [
            SampleHabit(
              iconColor: AppColors.habitColors[0],
              button: SampleHabitCheckButtonAnimated(),
            ),
            UtilityWidgets.mediumVSeparator,
            const Text("Mark your progress", style: AppText.titleTextStyle),
            UtilityWidgets.littleVSeparator,
            const Text(
              "Each day you complete a habit, tap the checkmark.",
              style: AppText.secondaryTextStyle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ],
    );
  }
}

class Page4 extends StatelessWidget {
  const Page4({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SampleHabitTap(
          animationInterval: 2,
          animationDuration: 1200,
          habitColor: 5,
          isLongPress: true,
        ),
        UtilityWidgets.mediumVSeparator,
        const Text("Edit or delete habits", style: AppText.titleTextStyle),
        UtilityWidgets.littleVSeparator,
        const Text.rich(
          style: AppText.secondaryTextStyle,
          textAlign: TextAlign.center,
          TextSpan(
            text: "Long press on a habit to",
            children: [
              TextSpan(
                text: " edit",
                style: TextStyle(color: Colors.cyan),
              ),
              TextSpan(text: " or"),
              TextSpan(
                text: " delete",
                style: TextStyle(color: Colors.redAccent),
              ),
              TextSpan(text: " it."),
            ],
          ),
        ),
      ],
    );
  }
}

class Page5 extends StatelessWidget {
  const Page5({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SampleHabitTap(
          animationInterval: 2,
          animationDuration: 1000,
          habitColor: 3,
          isLongPress: false,
        ),
        UtilityWidgets.mediumVSeparator,
        const Text("Edit or delete habits", style: AppText.titleTextStyle),
        UtilityWidgets.littleVSeparator,
        const Text(
          "Tap on a habit to see its details.",
          style: AppText.secondaryTextStyle,
        ),
      ],
    );
  }
}

class SampleAddHabitButton extends StatelessWidget {
  const SampleAddHabitButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.brandPrimary,
            borderRadius: BorderRadius.circular(50),
          ),

          alignment: Alignment.center,
          child: const Icon(Icons.add, color: AppColors.textPrimary),
        ),
        SplashAnim(duration: 300, interval: 1, size: 3),
      ],
    );
  }
}
