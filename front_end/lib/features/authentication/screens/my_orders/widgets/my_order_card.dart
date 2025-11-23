import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../../../../orders/controllers/order_controller.dart';

class MyOrderCard extends StatelessWidget {
  final Map<String, dynamic> order;

  const MyOrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final status = order['status'] ?? 'aceito';
    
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
                    color: _getStatusColor(status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(status),
                    style: const TextStyle(
                      fontSize: 12,
                      color: ConsColors.white,
                      fontWeight: FontWeight.w500,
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
              'Cliente: ${order['cliente_nome'] ?? order['clientName'] ?? 'Cliente'}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            if (status == 'aceito') ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final controller = Get.find<OrderController>();
                        await controller.cancelOrder(order['id']);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ConsColors.error,
                        side: const BorderSide(color: ConsColors.error),
                      ),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.snackbar(
                          'Em Desenvolvimento',
                          'Funcionalidade de chat em breve!',
                          backgroundColor: ConsColors.primary,
                          colorText: ConsColors.blackText,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ConsColors.primary,
                        foregroundColor: ConsColors.blackText,
                      ),
                      child: const Text('Conversar'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'aceito':
        return ConsColors.primary;
      case 'concluido':
        return ConsColors.success;
      case 'cancelado':
        return ConsColors.error;
      default:
        return ConsColors.gray;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'aceito':
        return 'Em Andamento';
      case 'concluido':
        return 'Concluído';
      case 'cancelado':
        return 'Cancelado';
      default:
        return 'Desconhecido';
    }
  }
}