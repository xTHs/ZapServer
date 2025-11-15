import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';

class HistoryList extends StatelessWidget {
  const HistoryList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          TTexts.completedServices,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: ConsColors.blackText,
          ),
        ),
        const SizedBox(height: 16),
        
        ...List.generate(
          3,
          (index) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ConsColors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: ConsColors.success),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Serviço ${index + 1} - Concluído',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
