import 'package:front_end/common/widgets/authentication/form_divider.dart';
import 'package:front_end/common/widgets/buttons/social_buttons.dart';
import 'package:front_end/features/authentication/screens/signup/widgets/signup_form.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:front_end/utils/constants/sizes.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});
  static const route = '/signup';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Title
              Text(
                TTexts.signUpTitle,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: ConsColors.blackText),
              ),
              const SizedBox(height: TSizes.spaceBtwSections),

              /// Form
              SignUpForm(),

              const SizedBox(height: TSizes.spaceBtwSections),

              /// Divider
              TFormDivider(dividerText: TTexts.orSignInWith),
              const SizedBox(height: TSizes.spaceBtwSections),

              /// Social Buttons
              const TSocialButtons()
            ],
          ),
        ),
      ),
    );
  }
}

