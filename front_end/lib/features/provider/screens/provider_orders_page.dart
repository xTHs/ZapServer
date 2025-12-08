import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/provider_orders_controller.dart';
import 'widgets/order_card.dart';
import 'widgets/filter_tabs.dart';
import 'widgets/cancel_dialog.dart';

class ProviderOrdersPage extends StatelessWidget {
  const ProviderOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ProviderOrdersController(Get.find()),
      tag: 'provider_orders',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Meus Pedidos',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
      ),
      body: Obx(
        () => controller.isLoadingOrders.value
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Filtros
                  FilterTabs(
                    selectedFilter: controller.selectedFilter.value,
                    onFilterChanged: (filter) => controller.setFilter(filter),
                    activeCount: controller.activeOrders.length,
                    completedCount: controller.completedOrders.length,
                    cancelledCount: controller.cancelledOrders.length,
                  ),

                  // Lista de pedidos
                  Expanded(
                    child: Obx(
                      () {
                        final filteredOrders = controller.getFilteredOrders();

                        if (filteredOrders.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _getEmptyIcon(controller.selectedFilter.value),
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _getEmptyMessage(controller.selectedFilter.value),
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: filteredOrders.length,
                          itemBuilder: (context, index) {
                            final order = filteredOrders[index];
                            return ProviderOrderCard(
                              order: order,
                              onCompleteService: () {
                                _showCompleteConfirmation(
                                  context,
                                  order.service.id,
                                  controller,
                                );
                              },
                              onCancelService: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => CancelServiceDialog(
                                    onConfirm: (reason) {
                                      controller.cancelService(
                                        order.service.id,
                                        reason,
                                      );
                                    },
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _showCompleteConfirmation(
    BuildContext context,
    int serviceId,
    ProviderOrdersController controller,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Concluir Serviço'),
        content: const Text(
          'Tem certeza que deseja marcar este serviço como concluído? O cliente receberá uma notificação para confirmar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              controller.completeService(serviceId);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            child: const Text(
              'Concluir',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getEmptyIcon(String filter) {
    switch (filter) {
      case 'completed':
        return Icons.check_circle_outline;
      case 'cancelled':
        return Icons.cancel_outlined;
      default:
        return Icons.assignment_outlined;
    }
  }

  String _getEmptyMessage(String filter) {
    switch (filter) {
      case 'completed':
        return 'Nenhum serviço concluído ainda';
      case 'cancelled':
        return 'Nenhum serviço cancelado';
      default:
        return 'Nenhum pedido ativo no momento';
    }
  }
}
