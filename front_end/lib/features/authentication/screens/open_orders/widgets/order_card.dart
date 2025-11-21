import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;

  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    order['title'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: ConsColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order['category'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: ConsColors.blackText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              order['description'],
              style: const TextStyle(
                fontSize: 14,
                color: ConsColors.gray,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: ConsColors.gray),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    order['address'],
                    style: const TextStyle(fontSize: 12, color: ConsColors.gray),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${TTexts.clientLabel}${order['clientName']}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Pedido #${order['id']} ${TTexts.orderAcceptedSuccess}'),
                      backgroundColor: ConsColors.green,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ConsColors.primary,
                  foregroundColor: ConsColors.blackText,
                ),
                child: const Text(TTexts.acceptOrderButton),
              ),
            ),
          ],
        ),
      ),
    );
  }
}