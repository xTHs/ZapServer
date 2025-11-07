import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/sizes.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:front_end/common/styles/spacing_style.dart';
import 'package:front_end/common/widgets/authentication/form_divider.dart';
import 'package:front_end/common/widgets/buttons/social_buttons.dart';
import 'widgets/login_header.dart';
import 'widgets/login_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  static const String route = '/login';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: TSpacingStyle.paddingWithAppBarHeight,
          child: Column(
            children: [
              /// Logo, Title & Sub-Title
              const TLoginHeader(),

              /// Form
              const TLoginForm(),

              /// Divider
              TFormDivider(dividerText: TTexts.orSignInWith),
              const SizedBox(height: TSizes.spaceBtwSections),

              /// Footer
              const TSocialButtons(),
              
              const SizedBox(height: TSizes.spaceBtwSections),
              
              /// Provider Registration Link
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/provider-signup'),
                child: const Text(
                  'Quer ser um prestador? Cadastre-se aqui',
                  style: TextStyle(
                    decoration: TextDecoration.underline,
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
