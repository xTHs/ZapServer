import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/sizes.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:front_end/utils/theme/app_colors.dart';
import 'package:front_end/common/styles/spacing_style.dart';
import 'package:front_end/common/widgets/authentication/form_divider.dart';
import 'package:front_end/common/widgets/buttons/social_buttons.dart';
import 'package:front_end/common/widgets/debug/api_status_widget.dart';
import 'widgets/login_header.dart';
import 'widgets/login_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  static const String route = '/login';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Padding(
          padding: TSpacingStyle.paddingWithAppBarHeight,
          child: Column(
            children: [
              const ApiStatusWidget(),
              const SizedBox(height: TSizes.spaceBtwItems),
              const TLoginHeader(),
              const TLoginForm(),
              TFormDivider(dividerText: TTexts.orSignInWith),
              const SizedBox(height: TSizes.spaceBtwSections),
              const TSocialButtons(),
              const SizedBox(height: TSizes.spaceBtwSections),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/provider-signup'),
                child: Text(
                  TTexts.providerRegistrationLink,
                  style: TextStyle(
                    decoration: TextDecoration.underline,
                    color: primary,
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
