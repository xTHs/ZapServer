import 'package:flutter/material.dart';
import '../../../../../core/design_system/design_system.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'widgets/contact_form.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ZapAppBar(title: TTexts.talkWithUs),
      body: const SafeArea(child: ContactForm()),
    );
  }
}
