import 'package:flutter/material.dart';
import '../../../../../core/design_system/design_system.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'widgets/settings_content.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ZapAppBar(title: TTexts.settings),
      body: const SafeArea(child: SettingsContent()),
    );
  }
}
