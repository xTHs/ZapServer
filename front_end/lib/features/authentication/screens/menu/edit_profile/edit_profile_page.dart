import 'package:flutter/material.dart';
import '../../../../../core/design_system/design_system.dart';
import 'widgets/edit_profile_form.dart';
import 'package:front_end/utils/constants/text_strings.dart';

class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ZapAppBar(title: TTexts.editProfile),
      body: const SafeArea(child: EditProfileForm()),
    );
  }
}
