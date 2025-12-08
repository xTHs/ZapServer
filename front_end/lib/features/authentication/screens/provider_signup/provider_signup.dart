import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/sizes.dart';
import 'package:front_end/common/styles/spacing_style.dart';
import 'package:front_end/core/design_system/design_system.dart';
import 'widgets/provider_signup_form.dart';

class ProviderSignupScreen extends StatelessWidget {
  const ProviderSignupScreen({super.key});
  static const String route = '/provider-signup';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary;

    return Scaffold(
      appBar: ZapAppBar(title: 'Cadastro de Prestador'),
      body: SingleChildScrollView(
        child: Padding(
          padding: TSpacingStyle.paddingWithAppBarHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Trabalhe Conosco!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: textPrimary),
              ),
              const SizedBox(height: TSizes.sm),
              Text(
                'Cadastre-se como prestador de serviços',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark ? ZapColors.darkTextSecondary : ZapColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwSections),
              const ProviderSignupForm(),
            ],
          ),
        ),
      ),
    );
  }
}
