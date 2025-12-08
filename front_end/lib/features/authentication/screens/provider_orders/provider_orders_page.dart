import 'package:flutter/material.dart';
import 'package:front_end/features/home/controllers/home_controller.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:get/get.dart';
import '../../../../features/services/controllers/service_controller.dart';
import '../open_orders/widgets/order_card.dart';

class ProviderOrdersPage extends StatelessWidget {
  const ProviderOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final serviceController = Get.find<ServiceController>();
    final homeController = Get.find<HomeController>();

    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          'Pedidos Disponíveis',
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Obx(() {
        if (serviceController.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final availableOrders = serviceController.services.where((service) {
          final status = service.status ?? '';
          return status == 'open' || status == 'in_progress';
        }).toList();

        if (availableOrders.isEmpty) {
          return const Center(
            child: Text('Nenhum pedido disponível no momento'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: availableOrders.length,
          itemBuilder: (context, index) {
            final service = availableOrders[index];
            final category = homeController.categories.firstWhereOrNull(
              (cat) => cat.id == service.categoriaId,
            );
            final categoryName = category?.nome ?? 'Categoria ${service.categoriaId}';

            return OrderCard(
              order: {
                'id': service.id,
                'title': service.titulo,
                'description': service.descricao ?? '',
                'category': categoryName,
                'categoryName': categoryName,
                'address': service.enderecoTexto ?? '',
                'clientName': service.cliente?.nome ?? 'Cliente',
                'createdAt': service.postedAt,
                'service': service,
              },
            );
          },
        );
      }),
    );
  }
}
