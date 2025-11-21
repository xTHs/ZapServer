import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../../../common/widgets/base_tile.dart';

class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const BaseTile(
      icon: Icons.image,
      title: TTexts.description,
    );
  }
}