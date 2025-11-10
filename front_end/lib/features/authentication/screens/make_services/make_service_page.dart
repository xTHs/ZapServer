import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'widgets/make_service_form.dart';

class MakeServicePage extends StatelessWidget {
  const MakeServicePage({super.key, this.preselectedCategory});

  final String? preselectedCategory;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          TTexts.createService,
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: ConsColors.blackText),
      ),
      body: SafeArea(
        child: MakeServiceForm(preselectedCategory: preselectedCategory),
      ),
    );
  }
}