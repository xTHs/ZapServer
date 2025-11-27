import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/categories.dart';
import '../../../services/controllers/service_controller.dart';
import 'widgets/order_card.dart';

class OpenOrdersPage extends StatefulWidget {
  const OpenOrdersPage({super.key, this.selectedCategory});
  
  final String? selectedCategory;

  @override
  State<OpenOrdersPage> createState() => _OpenOrdersPageState();
}

class _OpenOrdersPageState extends State<OpenOrdersPage> {
  String? _selectedCategory;
  final ServiceController _serviceController = Get.find<ServiceController>();
  
  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.selectedCategory;
    _serviceController.loadServices();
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
            child: Obx(() {
              final services = _serviceController.services
                  .where((service) => service.status == 'open')
                  .toList();
              
              if (services.isEmpty) {
                return const Center(
                  child: Text('Nenhum pedido aberto encontrado'),
                );
              }
              
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final service = services[index];
                  return OrderCard(
                    order: {
                      'id': service.id,
                      'title': service.titulo,
                      'description': service.descricao ?? '',
                      'category': 'Categoria ${service.categoriaId}',
                      'address': service.enderecoTexto ?? '',
                      'clientName': 'Cliente #${service.clienteId}',
                      'createdAt': service.postedAt,
                      'service': service,
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

