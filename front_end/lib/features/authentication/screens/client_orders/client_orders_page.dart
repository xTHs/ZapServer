import 'package:flutter/material.dart';
import 'package:front_end/features/services/models/service_model.dart';
import 'package:front_end/features/home/controllers/home_controller.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:get/get.dart';
import '../../../../features/services/controllers/service_controller.dart';
import '../../controllers/auth_controller.dart';
import 'widgets/client_order_card.dart';

class ClientOrdersPage extends StatelessWidget {
  const ClientOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final serviceController = Get.find<ServiceController>();
    final authController = Get.find<AuthController>();
    final homeController = Get.find<HomeController>();
    final currentUserId = authController.user.value?.id;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: ConsColors.background,
        appBar: AppBar(
          backgroundColor: ConsColors.primary,
          title: const Text(
            'Meus Pedidos',
            style: TextStyle(
              color: ConsColors.blackText,
              fontWeight: FontWeight.w600,
            ),
          ),
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            labelColor: ConsColors.blackText,
            tabs: [
              Tab(text: 'Ativos'),
              Tab(text: 'Concluídos'),
            ],
          ),
        ),
        body: Obx(() {
          if (serviceController.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final myOrders = serviceController.services.where((service) {
            return service.clienteId == currentUserId;
          }).toList();

          final activeOrders = myOrders.where((service) {
            final status = service.status ?? '';
            return status == 'open' || status == 'with_offers' || status == 'in_progress' || status == 'awaiting_final_payment';
          }).toList();

          final completedOrders = myOrders.where((service) {
            final status = service.status ?? '';
            return status == 'completed' || status == 'cancelled';
          }).toList();

          return TabBarView(
            children: [
              _buildOrdersList(activeOrders, homeController),
              _buildOrdersList(completedOrders, homeController),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildOrdersList(
    List<ServiceModel> orders,
    HomeController homeController,
  ) {
    if (orders.isEmpty) {
      return const Center(
        child: Text('Nenhum pedido encontrado'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final service = orders[index];
        final category = homeController.categories.firstWhereOrNull(
          (cat) => cat.id == service.categoriaId,
        );
        final categoryName = category?.nome ?? 'Categoria ${service.categoriaId}';

        return ClientOrderCard(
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
            'clienteId': service.clienteId,
            'status': service.status,
          },
        );
      },
    );
  }
}
