import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../common/widgets/base/section_title.dart';
import '../../../../core/design_system/design_system.dart';
import '../../controllers/provider_search_controller.dart';
import 'order_card_horizontal.dart';

class RecommendedOrdersSection extends StatelessWidget {
  const RecommendedOrdersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProviderSearchController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Pedidos Recomendados'),
        const SizedBox(height: 14),
        Obx(
          () {
            if (controller.isLoadingRecommended.value) {
              return const SizedBox(
                height: 140,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (controller.recommendedOrders.isEmpty) {
              return SizedBox(
                height: 140,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.recommend_outlined,
                        size: 40,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Nenhuma recomendação no momento',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: controller.recommendedOrders.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final order = controller.recommendedOrders[index];
                  return SizedBox(
                    width: 280,
                    child: OrderCardHorizontal(order: order),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
