import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'widgets/become_provider_content.dart';

class BecomeProviderPage extends StatelessWidget {
  const BecomeProviderPage({super.key});
  static const String route = '/become-provider';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          TTexts.workWithUs,
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: ConsColors.blackText),
      ),
      body: const SafeArea(
        child: BecomeProviderContent(),
      ),
    );
  }
}