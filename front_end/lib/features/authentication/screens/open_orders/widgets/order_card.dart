import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../../orders/controllers/order_controller.dart';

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
                    order['titulo'] ?? order['title'] ?? 'Sem título',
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
                    order['categoria'] ?? order['category'] ?? 'Categoria',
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
              order['descricao'] ?? order['description'] ?? 'Sem descrição',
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
                    order['endereco'] ?? order['address'] ?? 'Sem endereço',
                    style: const TextStyle(fontSize: 12, color: ConsColors.gray),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${TTexts.clientLabel}${order['cliente_nome'] ?? order['clientName'] ?? 'Cliente'}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final controller = Get.find<OrderController>();
                      await controller.acceptOrder(order['id']);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ConsColors.primary,
                      foregroundColor: ConsColors.blackText,
                    ),
                    child: const Text(TTexts.acceptOrderButton),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final controller = Get.find<OrderController>();
                      await controller.rejectOrder(order['id']);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ConsColors.error,
                      side: const BorderSide(color: ConsColors.error),
                    ),
                    child: const Text('Recusar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}