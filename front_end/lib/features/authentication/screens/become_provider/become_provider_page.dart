import 'package:flutter/material.dart';
import 'package:front_end/core/design_system/design_system.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'widgets/become_provider_content.dart';

class BecomeProviderPage extends StatelessWidget {
  const BecomeProviderPage({super.key});
  static const String route = '/become-provider';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: ZapAppBar(title: TTexts.workWithUs),
      body: SafeArea(child: BecomeProviderContent()),
    );
  }
}
