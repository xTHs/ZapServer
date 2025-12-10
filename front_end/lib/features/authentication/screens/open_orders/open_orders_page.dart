import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../../../services/controllers/service_controller.dart';
import 'package:front_end/features/home/controllers/home_controller.dart';
import '../../controllers/auth_controller.dart';
import 'widgets/order_card.dart';

class OpenOrdersPage extends StatefulWidget {
  const OpenOrdersPage({
    super.key,
    this.selectedCategory, // nome da categoria opcional
  });

  /// Nome da categoria pré-selecionada (ex.: "Elétrica")
  final String? selectedCategory;

  @override
  State<OpenOrdersPage> createState() => _OpenOrdersPageState();
}

class _OpenOrdersPageState extends State<OpenOrdersPage> {
  /// 0 = todas as categorias
  int _selectedCategoryId = 0;

  final ServiceController _serviceController = Get.find<ServiceController>();
  final HomeController _homeController = Get.find<HomeController>();
  final AuthController _authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();

    // Garante que categorias estão carregadas
    if (_homeController.categories.isEmpty) {
      _homeController.loadCategories();
    }

    // Se veio uma categoria pré-selecionada por NOME, converte para ID
    if (widget.selectedCategory != null) {
      final category = _homeController.categories.firstWhereOrNull(
        (cat) => cat.nome == widget.selectedCategory,
      );
      if (category != null) {
        _selectedCategoryId = category.id;
      }
    }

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
        iconTheme: const IconThemeData(
          color: ConsColors.blackText,
        ),
      ),
      body: Column(
        children: [
          // FILTRO POR CATEGORIA
          Padding(
            padding: const EdgeInsets.all(16),
            child: Obx(() {
              final categories = _homeController.categories;

              return DropdownButtonFormField<int>(
                value: _selectedCategoryId,
                decoration: const InputDecoration(
                  labelText: 'Filtrar por categoria',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<int>(
                    value: 0,
                    child: Text('Todas as categorias'),
                  ),
                  ...categories.map(
                    (cat) => DropdownMenuItem<int>(
                      value: cat.id,
                      child: Text(cat.nome),
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedCategoryId = value;
                  });
                },
              );
            }),
          ),

          // LISTA DE PEDIDOS
          Expanded(
            key: ValueKey(_authController.user.value?.tipo ?? 'none'),
            child: Obx(() {
              final allServices = _serviceController.services;
              final currentUser = _authController.user.value;
              final isClient = currentUser?.tipo == 'cliente';
              
              print('DEBUG OpenOrders: User type: ${currentUser?.tipo}');
              print('DEBUG OpenOrders: User ID: ${currentUser?.id}');
              print('DEBUG OpenOrders: Is client: $isClient');
              print('DEBUG OpenOrders: Total services: ${allServices.length}');

              final services = allServices.where((service) {
                // Filtrar por status baseado no tipo de usuário
                if (isClient) {
                  // Cliente: mostrar apenas seus pedidos abertos
                  if (service.status != 'open') return false;
                  if (service.clienteId != currentUser?.id) {
                    print('DEBUG: Filtering out service ${service.id} - clienteId: ${service.clienteId} vs userId: ${currentUser?.id}');
                    return false;
                  }
                } else {
                  // Prestador: mostrar TODOS os pedidos abertos (de outros clientes)
                  if (service.status != 'open') return false;
                  // Prestador não deve ver seus próprios pedidos como cliente
                  if (service.clienteId == currentUser?.id) return false;
                }

                // 0 = todas as categorias (sem filtro)
                if (_selectedCategoryId == 0) return true;

                // Compara INT com INT
                return service.categoriaId == _selectedCategoryId;
              }).toList();
              
              print('DEBUG OpenOrders: Filtered services: ${services.length}');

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

                  // Buscar o nome da categoria no HomeController
                  final category = _homeController.categories.firstWhereOrNull(
                    (cat) => cat.id == service.categoriaId,
                  );
                  final String categoryName =
                      category?.nome ?? 'Categoria ${service.categoriaId}';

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
          ),
        ],
      ),
    );
  }
}
