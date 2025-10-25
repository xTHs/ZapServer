import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:front_end/utils/constants/image_strings.dart';
import 'package:front_end/utils/constants/sizes.dart';
import 'package:front_end/utils/constants/colors.dart';

class TLoginHeader extends StatelessWidget {
  const TLoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Center( // garante centralização no espaço disponível
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image(
            height: 150,
            width: 150,
            alignment: Alignment.center,
            image: const AssetImage(TImages.lightAppLogo),
          ),
          const SizedBox(height: TSizes.spaceBtwItems),
          Text(
            TTexts.loginTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: ConsColors.blackText,
                ),
          ),
          const SizedBox(height: TSizes.sm),
          Text(
            TTexts.loginSubTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
