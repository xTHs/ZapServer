import 'package:flutter/material.dart';
import '../../../utils/constants/image_strings.dart';
import '../../../utils/constants/sizes.dart';
import '../base/social_icon_button.dart';

class TSocialButtons extends StatelessWidget {
  const TSocialButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SocialIconButton(
          imagePath: TImages.google,
          onPressed: () {},
        ),
        const SizedBox(width: TSizes.spaceBtwItems),
        SocialIconButton(
          imagePath: TImages.facebook,
          onPressed: () {},
        ),
      ],
    );
  }
}
