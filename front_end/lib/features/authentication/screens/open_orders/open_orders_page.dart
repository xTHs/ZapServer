import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/categories.dart';
import '../../../orders/controllers/order_controller.dart';
import 'widgets/order_card.dart';

class OpenOrdersPage extends StatefulWidget {
  const OpenOrdersPage({super.key, this.selectedCategory});
  
  final String? selectedCategory;

  @override
  State<OpenOrdersPage> createState() => _OpenOrdersPageState();
}

class _OpenOrdersPageState extends State<OpenOrdersPage> {
  String? _selectedCategory;
  
  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.selectedCategory;
  }

  List<Map<String, dynamic>> _getFilteredOrders(OrderController controller) {
    final orders = controller.openOrders;
    
    if (_selectedCategory == null || _selectedCategory == 'Todas') {
      return orders;
    }
    return orders.where((order) => order['categoria'] == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          'Pedidos Abertos',
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: ConsColors.blackText),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Filtrar por categoria',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todas as categorias')),
                ...AppCategories.dropdownItems,
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
            ),
          ),
          Expanded(
            child: GetBuilder<OrderController>(
              builder: (controller) => Obx(() {
                if (controller.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: ConsColors.primary,
                    ),
                  );
                }
                
                final filteredOrders = _getFilteredOrders(controller);
                
                if (filteredOrders.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 64,
                          color: ConsColors.gray,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Nenhum pedido disponível',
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
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      return OrderCard(order: filteredOrders[index]);
                    },
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

