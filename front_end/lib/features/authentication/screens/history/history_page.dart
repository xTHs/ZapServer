import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../../../services/controllers/service_controller.dart';
import '../../controllers/auth_controller.dart';
import '../open_orders/widgets/order_card.dart';
import '../../../home/controllers/home_controller.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final serviceController = Get.find<ServiceController>();
    final authController = Get.find<AuthController>();
    final homeController = Get.find<HomeController>();
    final currentUser = authController.user.value;
    final isClient = currentUser?.tipo == 'cliente';

    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          'Histórico',
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: ConsColors.blackText),
      ),
      body: Obx(() {
        if (serviceController.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final historyOrders = serviceController.services.where((service) {
          final status = service.status ?? '';
          final isHistoryStatus = status == 'completed' || status == 'cancelled';
          
          if (!isHistoryStatus) return false;
          
          // Cliente vê apenas seus pedidos
          if (isClient) {
            return service.clienteId == currentUser?.id;
          }
          
          // Prestador vê pedidos que ele aceitou/trabalhou
          return service.prestadorId == currentUser?.id;
        }).toList();

        if (historyOrders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.history,
                  size: 64,
                  color: ConsColors.gray.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'Nenhum histórico encontrado',
                  style: TextStyle(
                    fontSize: 16,
                    color: ConsColors.gray.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => serviceController.loadServices(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: historyOrders.length,
            itemBuilder: (context, index) {
              final service = historyOrders[index];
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
                  'status': service.status,
                  'service': service,
                },
              );
            },
          ),
        );
      }),
    );
  }
}
