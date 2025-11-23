import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../../../orders/controllers/order_controller.dart';
import 'widgets/my_order_card.dart';

class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        iconTheme: const IconThemeData(color: ConsColors.blackText),
      ),
      body: GetBuilder<OrderController>(
        builder: (controller) => Obx(() {
          if (controller.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: ConsColors.primary,
              ),
            );
          }
          
          if (controller.myOrders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 64,
                    color: ConsColors.gray,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Nenhum pedido aceito ainda',
                    style: TextStyle(
                      fontSize: 16,
                      color: ConsColors.gray,
                    ),
                  ),
                ],
              ),
            );
          }
          
          return RefreshIndicator(
            onRefresh: () => controller.refreshData(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.myOrders.length,
              itemBuilder: (context, index) {
                return MyOrderCard(order: controller.myOrders[index]);
              },
            ),
          );
        }),
      ),
    );
  }
}