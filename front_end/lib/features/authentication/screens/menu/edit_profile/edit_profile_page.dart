import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'widgets/edit_profile_form.dart';
import 'package:front_end/utils/constants/text_strings.dart';

class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          TTexts.editProfile,
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: ConsColors.blackText),
      ),
      body: const SafeArea(
        child: EditProfileForm(),
      ),
    );
  }
}