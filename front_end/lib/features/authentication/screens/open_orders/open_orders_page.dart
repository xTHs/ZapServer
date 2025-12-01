import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../../../services/controllers/service_controller.dart';
import 'package:front_end/features/home/controllers/home_controller.dart';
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
            child: Obx(() {
              final allServices = _serviceController.services;

              final services = allServices.where((service) {
                // Só pedidos abertos
                if (service.status != 'open') return false;

                // 0 = todas as categorias (sem filtro)
                if (_selectedCategoryId == 0) return true;

                // Compara INT com INT
                return service.categoriaId == _selectedCategoryId;
              }).toList();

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

                  // 🔥 Buscar o nome da categoria no HomeController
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
                      // agora manda o NOME, não "Categoria 3"
                      'category': categoryName,
                      'categoryName': categoryName, // opcional, ajuda no detalhe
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
