import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/sizes.dart';
import 'package:front_end/common/styles/spacing_style.dart';
import 'widgets/provider_signup_form.dart';

class ProviderSignupScreen extends StatelessWidget {
  const ProviderSignupScreen({super.key});
  static const String route = '/provider-signup';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cadastro de Prestador'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: TSpacingStyle.paddingWithAppBarHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Trabalhe Conosco!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: TSizes.sm),
              Text(
                'Cadastre-se como prestador de serviços',
                style: Theme.of(context).textTheme.bodyMedium,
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