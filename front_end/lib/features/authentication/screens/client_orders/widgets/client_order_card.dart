import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../features/services/controllers/service_controller.dart';
import '../../../../../features/services/models/service_model.dart';

class ClientOrderCard extends StatelessWidget {
  final ServiceModel service;
  final int? currentUserId;

  const ClientOrderCard({
    super.key,
    required this.service,
    this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    final status = service.status ?? '';
    final titulo = service.titulo ?? 'Sem título';
    final descricao = service.descricao ?? '';
    final preco = service.precoEstimado ?? 0.0;
    final prestadorNome = service.prestador?.nome ?? 'Aguardando prestador';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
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
                    titulo,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildStatusChip(status),
              ],
            ),
            const SizedBox(height: 8),
            Text('Prestador: $prestadorNome'),
            const SizedBox(height: 8),
            Text(descricao),
            const SizedBox(height: 8),
            Text(
              'R\$ ${preco.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            if (_isServiceOwner() && _canEdit()) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _editService(context),
                      icon: const Icon(Icons.edit),
                      label: const Text('Editar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _deleteService(context),
                      icon: const Icon(Icons.delete),
                      label: const Text('Excluir'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;

    switch (status) {
      case 'open':
        color = Colors.blue;
        label = 'Aberto';
        break;
      case 'in_progress':
        color = Colors.orange;
        label = 'Em Andamento';
        break;
      case 'completed':
        color = Colors.green;
        label = 'Concluído';
        break;
      case 'cancelled':
        color = Colors.red;
        label = 'Cancelado';
        break;
      default:
        color = Colors.grey;
        label = status;
    }

    return Chip(
      label: Text(label, style: const TextStyle(color: Colors.white)),
      backgroundColor: color,
    );
  }

  bool _isServiceOwner() {
    return service.clienteId == currentUserId;
  }

  bool _canEdit() {
    final status = service.status ?? '';
    return status != 'completed' && status != 'cancelled';
  }

  void _editService(BuildContext context) {
    Get.toNamed('/edit-service', arguments: service);
  }

  void _deleteService(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: const Text('Deseja realmente excluir este pedido?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              Get.find<ServiceController>().deleteService(service.id);
            },
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
