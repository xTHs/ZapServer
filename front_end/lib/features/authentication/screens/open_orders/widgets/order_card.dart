import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../../services/controllers/service_controller.dart';
import '../../service_detail/service_detail_page.dart';

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;

  const OrderCard({super.key, required this.order});

  Widget _buildActionButton() {
    final service = order['service'];
    final status = service?.status ?? order['status'] ?? 'open';
    
    // Se o pedido está aberto, mostrar botão de aceitar
    if (status == 'open') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () async {
            try {
              final serviceController = Get.find<ServiceController>();
              await serviceController.updateServiceStatus(order['id'], 'in_progress');
              Get.snackbar(
                'Sucesso',
                'Pedido aceito! Agora está em andamento.',
                backgroundColor: ConsColors.primary,
                colorText: ConsColors.blackText,
              );
            } catch (e) {
              Get.snackbar(
                'Erro',
                'Erro ao aceitar pedido',
                backgroundColor: ConsColors.red,
                colorText: ConsColors.white,
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: ConsColors.primary,
            foregroundColor: ConsColors.blackText,
          ),
          child: const Text('Aceitar Pedido'),
        ),
      );
    }
    
    // Se o pedido está em andamento, mostrar botão de concluir
    if (status == 'in_progress') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () async {
            try {
              final serviceController = Get.find<ServiceController>();
              await serviceController.updateServiceStatus(order['id'], 'completed');
              Get.snackbar(
                'Sucesso',
                'Pedido concluído!',
                backgroundColor: ConsColors.green,
                colorText: ConsColors.white,
              );
            } catch (e) {
              Get.snackbar(
                'Erro',
                'Erro ao concluir pedido',
                backgroundColor: ConsColors.red,
                colorText: ConsColors.white,
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: ConsColors.green,
            foregroundColor: ConsColors.white,
          ),
          child: const Text('Concluir Pedido'),
        ),
      );
    }
    
    // Se já está concluído ou cancelado, mostrar badge de status
    if (status == 'completed') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ConsColors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: ConsColors.green, size: 20),
            SizedBox(width: 8),
            Text(
              'Pedido Concluído',
              style: TextStyle(
                color: ConsColors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }
    
    if (status == 'cancelled') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ConsColors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cancel, color: ConsColors.red, size: 20),
            SizedBox(width: 8),
            Text(
              'Pedido Cancelado',
              style: TextStyle(
                color: ConsColors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }
    
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ServiceDetailPage(service: order),
            ),
          );
        },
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
            _buildActionButton(),
          ],
          ),
        ),
      ),
    );
  }
}