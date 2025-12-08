import 'package:flutter/material.dart';
import '../../../../../core/design_system/design_system.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'widgets/history_list.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ZapAppBar(title: TTexts.history),
      body: const SafeArea(child: HistoryList()),
    );
  }
}
