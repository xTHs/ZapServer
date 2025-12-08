import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../common/widgets/base/section_title.dart';
import '../../controllers/provider_search_controller.dart';
import 'order_card_vertical.dart';

class AvailableOrdersSection extends StatelessWidget {
  const AvailableOrdersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProviderSearchController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Pedidos Disponíveis'),
        const SizedBox(height: 14),
        Obx(
          () {
            if (controller.isLoadingAvailable.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.availableOrders.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.work_outline,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Nenhum pedido disponível',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Novos pedidos de clientes aparecerão aqui',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.availableOrders.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = controller.availableOrders[index];
                return OrderCardVertical(order: order);
              },
            );
          },
        ),
      ],
    );
  }
}
