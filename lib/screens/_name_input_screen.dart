import 'package:flutter/material.dart';
import 'package:new_habit_tracker/common/styles/app_colors.dart';
import 'package:new_habit_tracker/common/styles/app_text.dart';
import 'package:new_habit_tracker/common/styles/utility_widgets.dart';
import 'package:new_habit_tracker/providers/user_provider.dart';
import 'package:new_habit_tracker/screens/home_screen.dart';
import 'package:provider/provider.dart';

class NameInputScreen extends StatelessWidget {
  const NameInputScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void goToHomeScreen() {
      Provider.of<UserProvider>(context, listen: false).setLaunchStage(1);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    }

    return Scaffold(
      appBar: AppBar(
        shape: BorderDirectional(
          bottom: BorderSide(width: 0, color: Colors.transparent),
        ),
        actions: [
          TextButton(
            onPressed: () => goToHomeScreen(),
            child: const Text('Skip', style: AppText.secondaryTextStyle),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          children: [
            Spacer(),
            NameInput(goToHomeScreen: goToHomeScreen),
            Spacer(),
            SizedBox(
              height: 50,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  goToHomeScreen();
                },
                child: const Text('Continue', style: AppText.primaryTextStyle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NameInput extends StatelessWidget {
  final Function goToHomeScreen;
  const NameInput({super.key, required this.goToHomeScreen});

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
          constraints: const BoxConstraints(maxWidth: 420, maxHeight: 50),
          child: TextField(
            textAlign: TextAlign.center,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              hint: Center(
                child: Text(
                  "Your name (Optional)",
                  style: AppText.secondaryTextStyle,
                ),
              ),
            ),
            onChanged: (value) {
              Provider.of<UserProvider>(
                context,
                listen: false,
              ).updateName(value);
            },
          ),
        ),
      ],
    );
  }
}

/*
class _ContinueButton extends StatelessWidget {
  const _ContinueButton({super.key});

  @override
  Widget build(BuildContext context) {
    return  SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              goToHomeScreen.call();
            },
            child: Text('Continue', style: AppText.primaryTextStyle),
          ),
        ),;
  }
}*/
/*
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
}*/
