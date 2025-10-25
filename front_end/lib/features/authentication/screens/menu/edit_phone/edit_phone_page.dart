import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'widgets/edit_phone_form.dart';

class EditPhonePage extends StatelessWidget {
  const EditPhonePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          TTexts.editPhoneTitle,
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: ConsColors.blackText),
      ),
      body: const SafeArea(
        child: EditPhoneForm(),
      ),
    );
  }
}