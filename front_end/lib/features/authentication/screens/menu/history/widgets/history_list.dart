import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../../../../common/widgets/service_widgets/order_tile.dart';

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
          5,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OrderTile(
              title: '${TTexts.servicesTab} ${index + 1} - ${TTexts.serviceCompleted}',
              onTap: () {},
            ),
          ),
        ),
      ],
    );
  }
}