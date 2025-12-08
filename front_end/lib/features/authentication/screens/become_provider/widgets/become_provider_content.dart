import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/core/design_system/design_system.dart';
import 'package:front_end/utils/constants/sizes.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../controllers/auth_controller.dart';
import '../../../../../common/widgets/buttons/custom_button.dart';

class BecomeProviderContent extends StatelessWidget {
  const BecomeProviderContent({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          TTexts.becomeProviderTitle,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: TSizes.spaceBtwItems),
        Text(
          TTexts.becomeProviderSubtitle,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: textPrimary),
        ),
        const SizedBox(height: TSizes.spaceBtwSections),
        const _BenefitsCard(),
        const SizedBox(height: TSizes.spaceBtwSections * 2),
        Obx(
          () => CustomButton(
            text: TTexts.becomeProviderButton,
            onPressed: () => authController.becomeProvider(),
            backgroundColor: Theme.of(context).primaryColor,
            textColor: Colors.white,
            isLoading: authController.isLoading,
          ),
        ),
      ],
    );
  }
}

class _BenefitsCard extends StatelessWidget {
  const _BenefitsCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              TTexts.providerBenefitsTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(TTexts.providerBenefit1, style: Theme.of(context).textTheme.bodyMedium),
            Text(TTexts.providerBenefit2, style: Theme.of(context).textTheme.bodyMedium),
            Text(TTexts.providerBenefit3, style: Theme.of(context).textTheme.bodyMedium),
            Text(TTexts.providerBenefit4, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
