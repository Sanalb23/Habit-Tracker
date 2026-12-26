import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:habit_tracker/common/styles/app_styles.dart';
import 'package:habit_tracker/common/styles/app_text.dart';
import 'package:habit_tracker/common/styles/utility_widgets.dart';
import 'package:habit_tracker/providers/user_provider.dart';
import 'package:habit_tracker/screens/main_shell_screen.dart';
import 'package:page_transition/page_transition.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NameInputScreen extends ConsumerStatefulWidget {
  const NameInputScreen({super.key});

  @override
  ConsumerState<NameInputScreen> createState() => _NameInputScreenState();
}

class _NameInputScreenState extends ConsumerState<NameInputScreen> {
  final _textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    void goToHomeScreen() {
      ref.read(userProvider.notifier).finishNameScreen();

      Navigator.pushAndRemoveUntil(
        context,
        PageTransition(
          type: PageTransitionType.fade,
          duration: AppStyles.mediumAnimationsDuration,
          child: const MainShellScreen(),
        ),
        (route) => false,
      );
    }

    void nameInputChanged(String name) {
      setState(() {
        ref.read(userProvider.notifier).updateName(name);
      });
    }

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          children: [
            Spacer(),
            NameInput(
              goToHomeScreen: goToHomeScreen,
              textController: _textController,
              onTextChanged: (value) => nameInputChanged(value),
            ),
            Spacer(),
            SizedBox(
              height: 50,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  goToHomeScreen();
                },
                child: Text(
                  _textController.text.isNotEmpty
                      ? 'onboarding.continue'.tr()
                      : 'onboarding.skip'.tr(),
                  style: AppText.titleTextStyle,
                ),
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
  final TextEditingController textController;
  final ValueChanged<String>? onTextChanged;
  const NameInput({
    super.key,
    required this.goToHomeScreen,
    required this.textController,
    this.onTextChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('onboarding.hello'.tr(), style: AppText.titleTextStyle),
        UtilityWidgets.littleVSeparator,
        Text(
          'onboarding.ask_name'.tr(),
          style: AppText.secondaryTextStyle,
          textAlign: TextAlign.center,
        ),
        UtilityWidgets.mediumVSeparator,

        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420, maxHeight: 50),
          child: TextField(
            controller: textController,
            textAlign: TextAlign.center,
            textAlignVertical: TextAlignVertical.top,
            style: AppText.primaryTextStyle,
            decoration: InputDecoration(
              hintText: 'onboarding.name_hint'.tr(),
              hintStyle: AppText.tertiaryTextStyle,
            ),
            onChanged: (value) => onTextChanged?.call(value),
          ),
        ),
      ],
    );
  }
}
