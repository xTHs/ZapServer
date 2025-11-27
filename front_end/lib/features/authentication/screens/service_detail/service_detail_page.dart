import 'package:flutter/material.dart';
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
          // Só mostra menu para clientes (donos do serviço)
          if (Get.find<AuthController>().user.value?.tipo == 'cliente')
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
            
            _buildInfoRow(Icons.description, 'Descrição', service['description'] ?? 'Descrição não disponível'),
            const SizedBox(height: 16),
            
            if (service['address'] != null && service['address'].toString().isNotEmpty)
              _buildInfoRow(Icons.location_on, 'Endereço', service['address'] ?? 'Endereço não disponível'),
            if (service['address'] != null && service['address'].toString().isNotEmpty)
              const SizedBox(height: 16),
            
            if (service['price'] != null)
              _buildInfoRow(Icons.attach_money, 'Preço Estimado', 'R\$ ${service['price'].toStringAsFixed(2)}'),
            if (service['price'] != null)
              const SizedBox(height: 16),
            
            if (service['createdAt'] != null)
              _buildInfoRow(Icons.calendar_today, 'Criado em', _formatDate(service['createdAt'])),
            if (service['createdAt'] != null)
            const SizedBox(height: 16),
            
            _buildInfoRow(Icons.category, 'Categoria', service['category'] ?? 'Categoria não disponível'),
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
                value ?? 'Não disponível',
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

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'Aberto':
        return ConsColors.blue;
      case 'Em andamento':
        return ConsColors.orange;
      case 'Concluído':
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