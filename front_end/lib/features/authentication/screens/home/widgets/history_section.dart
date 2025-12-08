import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'history_tile.dart';
import '../../../../../features/services/controllers/service_controller.dart';
import '../../../controllers/auth_controller.dart';
import '../../history/history_page.dart';

class HistorySection extends StatelessWidget {
  const HistorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final serviceController = Get.find<ServiceController>();
    final authController = Get.find<AuthController>();
    final currentUser = authController.user.value;
    final isClient = currentUser?.tipo == 'cliente';

    return Obx(() {
      final historyOrders = serviceController.services.where((service) {
        final status = service.status ?? '';
        final isHistoryStatus = status == 'completed' || status == 'cancelled';
        
        if (!isHistoryStatus) return false;
        
        if (isClient) {
          return service.clienteId == currentUser?.id;
        }
        
        return service.prestadorId == currentUser?.id;
      }).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                TTexts.history,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: ConsColors.blackText,
                ),
              ),
              if (historyOrders.isNotEmpty)
                TextButton(
                  onPressed: () => Get.to(() => const HistoryPage()),
                  child: const Text('Ver todos'),
                ),
            ],
          ),
          const SizedBox(height: 14),
          historyOrders.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Nenhum histórico ainda',
                      style: TextStyle(color: ConsColors.textGrey),
                    ),
                  ),
                )
              : Column(
                  children: historyOrders.take(3).map((service) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HistoryTile(
                        title: service.titulo,
                        description: service.descricao ?? '',
                        status: service.status ?? '',
                        onTap: () => Get.to(() => const HistoryPage()),
                      ),
                    );
                  }).toList(),
                ),
        ],
      );
    });
  }
}