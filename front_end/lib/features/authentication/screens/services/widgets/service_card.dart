import 'package:flutter/material.dart';
import 'package:front_end/features/authentication/controllers/auth_controller.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../../service_detail/service_detail_page.dart';
import '../../../../../features/services/controllers/service_controller.dart';

class ServiceCard extends StatelessWidget {
  final Map<String, dynamic> service;

  const ServiceCard({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ServiceDetailPage(service: service),
            ),
          );
          if (result == true) {
            Get.find<ServiceController>().loadServices();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      service['title'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(service['status']),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          service['status'],
                          style: const TextStyle(
                            fontSize: 12,
                            color: ConsColors.white,
                          ),
                        ),
                      ),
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
                ],
              ),
              const SizedBox(height: 8),
              Text(
                service['description'],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  color: ConsColors.gray,
                ),
              ),
              const SizedBox(height: 8),
              if (service['address'] != null && service['address'].toString().isNotEmpty)
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: ConsColors.gray),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        service['address'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: ConsColors.gray),
                      ),
                    ),
                  ],
                ),
              if (service['price'] != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      'R\$ ${service['price'].toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: ConsColors.primary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'aberto':
      case 'pendente':
        return ConsColors.blue;
      case 'em andamento':
      case 'aceito':
        return ConsColors.orange;
      case 'concluido':
      case 'concluído':
        return ConsColors.green;
      case 'cancelado':
        return ConsColors.error;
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
        await Get.toNamed('/edit-service', arguments: serviceData);
      }
    } else if (action == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmar exclusão'),
          content: const Text('Deseja realmente deletar este serviço?'),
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
      }
    }
  }

  bool _isServiceOwner() {
    try {
      final authController = Get.find<AuthController>();
      final currentUser = authController.user.value;
      
      if (currentUser == null || currentUser.tipo != 'cliente') {
        return false;
      }
      
      final clientId = service['clienteId'];
      return clientId == currentUser.id;
    } catch (e) {
      return false;
    }
  }

  bool _canEdit() {
    final status = service['status']?.toString().toLowerCase() ?? '';
    return status != 'completed' && status != 'cancelled' && status != 'concluído' && status != 'cancelado';
  }
}