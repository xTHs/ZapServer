import 'package:flutter/material.dart';
import 'package:front_end/features/home/controllers/home_controller.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../../features/services/controllers/service_controller.dart';
import '../../../authentication/controllers/auth_controller.dart';

class ServiceDetailPage extends StatelessWidget {
  final Map<String, dynamic> service;

  const ServiceDetailPage({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          'Detalhes do Pedido',
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: ConsColors.blackText),
        actions: [
          // Só mostra menu para o dono do serviço e se não estiver concluído
          if (_isServiceOwner() && _canEdit())
            PopupMenuButton<String>(
              onSelected: (value) => _handleMenuAction(context, value),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: ConsColors.primary),
                      SizedBox(width: 8),
                      Text('Editar'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: ConsColors.error),
                      SizedBox(width: 8),
                      Text('Deletar'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              service['title'] ?? 'Título não disponível',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getStatusColor(service['status']),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                service['status'] ?? 'Status não disponível',
                style: const TextStyle(
                  color: ConsColors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            
            _buildInfoRow(
              Icons.description,
              'Descrição',
              service['description'] ?? 'Descrição não disponível',
            ),
            const SizedBox(height: 16),
            
            if (service['address'] != null && service['address'].toString().isNotEmpty)
              _buildInfoRow(
                Icons.location_on,
                'Endereço',
                service['address'] ?? 'Endereço não disponível',
              ),
            if (service['address'] != null && service['address'].toString().isNotEmpty)
              const SizedBox(height: 16),
            
            if (service['price'] != null)
              _buildInfoRow(
                Icons.attach_money,
                'Preço Estimado',
                'R\$ ${service['price'].toStringAsFixed(2)}',
              ),
            if (service['price'] != null)
              const SizedBox(height: 16),
            
            if (service['createdAt'] != null)
              _buildInfoRow(
                Icons.calendar_today,
                'Criado em',
                _formatDate(service['createdAt']),
              ),
            if (service['createdAt'] != null)
              const SizedBox(height: 16),
            
            // 🔥 Aqui aplicamos a lógica de converter ID -> nome da categoria
            _buildInfoRow(
              Icons.category,
              'Categoria',
              _getCategoryName(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: ConsColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: ConsColors.gray,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  color: ConsColors.blackText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Converte o que veio em [service['category']] ou [service['categoria_id']]
  /// para o NOME da categoria usando o HomeController.
  String _getCategoryName() {
    // 1) Se já vier o nome pronto no map, usamos direto
    if (service['categoryName'] is String &&
        (service['categoryName'] as String).trim().isNotEmpty) {
      return service['categoryName'] as String;
    }

    // 2) Pega o valor bruto da categoria (pode ser id ou já ser nome)
    final dynamic raw = service['category'] ?? service['categoria_id'];

    // Se já for String não numérica, consideramos que é nome
    if (raw is String && raw.trim().isNotEmpty && int.tryParse(raw) == null) {
      return raw;
    }

    // 3) Tentar extrair ID (int)
    int? id;
    if (raw is int) {
      id = raw;
    } else if (raw is String) {
      id = int.tryParse(raw);
    }

    if (id == null) {
      return 'Categoria não disponível';
    }

    // 4) Buscar no HomeController pelo ID
    try {
      final homeController = Get.find<HomeController>();
      final category = homeController.categories.firstWhereOrNull(
        (c) => c.id == id,
      );
      if (category != null && category.nome.isNotEmpty) {
        return category.nome;
      }
    } catch (_) {
      // Se não tiver HomeController registrado ou der erro, cai no fallback
    }

    // 5) Fallback
    return 'Categoria $id';
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'aberto':
        return ConsColors.blue;
      case 'em andamento':
        return ConsColors.orange;
      case 'concluído':
      case 'concluido':
        return ConsColors.green;
      default:
        return ConsColors.gray;
    }
  }

  void _handleMenuAction(BuildContext context, String action) async {
    if (action == 'edit') {
      final controller = Get.find<ServiceController>();
      final fullService = await controller.getServiceById(service['id']);
      
      if (fullService != null) {
        final serviceData = {
          'id': fullService.id,
          'titulo': fullService.titulo,
          'descricao': fullService.descricao,
          'categoria_id': fullService.categoriaId,
          'endereco_texto': fullService.enderecoTexto,
          'latitude': fullService.latitude,
          'longitude': fullService.longitude,
          'preco_estimado': fullService.precoEstimado,
        };
        final result = await Get.toNamed('/edit-service', arguments: serviceData);
        if (result == true) {
          Get.back(result: true);
        }
      }
    } else if (action == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmar exclusão'),
          content: const Text('Deseja realmente deletar este pedido?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Deletar', style: TextStyle(color: ConsColors.error)),
            ),
          ],
        ),
      );

      if (confirm == true && context.mounted) {
        final controller = Get.find<ServiceController>();
        await controller.deleteService(service['id']);
        if (context.mounted) Get.back(result: true);
      }
    }
  }

  bool _isServiceOwner() {
    final currentUser = Get.find<AuthController>().user.value;
    if (currentUser == null || currentUser.tipo != 'cliente') {
      return false;
    }
    
    // Try different possible field names for client ID
    final clientId = service['clienteId'] ?? service['cliente_id'] ?? service['clientId'];
    return clientId == currentUser.id;
  }

  bool _canEdit() {
    final status = service['status']?.toString().toLowerCase() ?? '';
    return status != 'completed' && status != 'cancelled' && status != 'concluído' && status != 'cancelado';
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Data não disponível';
    
    DateTime dateTime;
    if (date is String) {
      try {
        dateTime = DateTime.parse(date);
      } catch (e) {
        return 'Data inválida';
      }
    } else if (date is DateTime) {
      dateTime = date;
    } else {
      return 'Data não disponível';
    }
    
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} às ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
