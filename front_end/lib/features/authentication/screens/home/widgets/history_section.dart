import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'history_tile.dart';

class HistorySection extends StatelessWidget {
  const HistorySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          TTexts.history,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: ConsColors.blackText,
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(
          5,
          (index) => const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: HistoryTile(),
          ),
        ),
      ],
    );
  }
}