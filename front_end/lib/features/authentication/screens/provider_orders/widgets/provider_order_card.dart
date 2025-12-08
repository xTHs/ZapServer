import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../features/services/controllers/service_controller.dart';
import '../../../../../features/services/models/service_model.dart';

class ProviderOrderCard extends StatelessWidget {
  final ServiceModel service;
  final int? currentUserId;

  const ProviderOrderCard({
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
    final clienteNome = service.cliente?.nome ?? 'Cliente';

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
            Text('Cliente: $clienteNome'),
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
            const SizedBox(height: 12),
            _buildActionButton(status),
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
      default:
        color = Colors.grey;
        label = status;
    }

    return Chip(
      label: Text(label, style: const TextStyle(color: Colors.white)),
      backgroundColor: color,
    );
  }

  Widget _buildActionButton(String status) {
    final serviceController = Get.find<ServiceController>();

    if (status == 'open') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => serviceController.updateServiceStatus(
            service.id,
            'in_progress',
          ),
          child: const Text('Aceitar Pedido'),
        ),
      );
    } else if (status == 'in_progress') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => serviceController.updateServiceStatus(
            service.id,
            'completed',
          ),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          child: const Text('Concluir Pedido'),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
