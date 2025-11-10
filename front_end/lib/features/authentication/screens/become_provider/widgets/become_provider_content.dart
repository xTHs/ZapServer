import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/sizes.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../controllers/auth_controller.dart';
import '../../../../../common/widgets/buttons/custom_button.dart';


class BecomeProviderContent extends StatelessWidget {
  const BecomeProviderContent({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          TTexts.becomeProviderTitle,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: TSizes.spaceBtwItems),
        
        Text(
          TTexts.becomeProviderSubtitle,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: ConsColors.blackText,
          ),
        ),
        const SizedBox(height: TSizes.spaceBtwSections),
        
        const _BenefitsCard(),
        
        const SizedBox(height: TSizes.spaceBtwSections * 2),
        
        Obx(() => CustomButton(
          text: TTexts.becomeProviderButton,
          onPressed: () => authController.becomeProvider(),
          backgroundColor: ConsColors.primary,
          textColor: ConsColors.blackText,
          isLoading: authController.isLoading.value,
        )),
      ],
    );
  }
}

class _BenefitsCard extends StatelessWidget {
  const _BenefitsCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: ConsColors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              TTexts.providerBenefitsTitle,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: ConsColors.blackText,
              ),
            ),
            const SizedBox(height: 8),
            const Text(TTexts.providerBenefit1),
            const Text(TTexts.providerBenefit2),
            const Text(TTexts.providerBenefit3),
            const Text(TTexts.providerBenefit4),
          ],
        ),
      ),
    );
  }
}