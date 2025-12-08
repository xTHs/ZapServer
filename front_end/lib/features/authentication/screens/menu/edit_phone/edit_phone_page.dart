import 'package:flutter/material.dart';
import '../../../../../core/design_system/design_system.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'widgets/edit_phone_form.dart';

class EditPhonePage extends StatelessWidget {
  const EditPhonePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ZapAppBar(title: TTexts.editPhoneTitle),
      body: const SafeArea(child: EditPhoneForm()),
    );
  }
}
