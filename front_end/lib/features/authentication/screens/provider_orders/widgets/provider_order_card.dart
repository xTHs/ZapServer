import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../features/services/controllers/service_controller.dart';
import '../../../../../features/services/controllers/oferta_controller.dart';
import '../../../../../features/services/models/service_model.dart';
import '../../../../../utils/constants/colors.dart';
import '../../service_detail/service_detail_page.dart';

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
            _buildActionButton(context, status),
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

  Widget _buildActionButton(BuildContext context, String status) {
    final ofertaController = Get.find<OfertaController>();

    // BOTÃO DE ENVIAR PREÇO FINAL
    if (status == 'in_progress') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () async {
            final precoController = TextEditingController(
              text: (service.precoEstimado ?? 0).toStringAsFixed(2),
            );

            final precoFinal = await showDialog<double>(
              context: context,
              builder: (ctx) {
                return AlertDialog(
                  title: const Text('Enviar preço final'),
                  content: TextField(
                    controller: precoController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Preço final (R\$)',
                      hintText: 'Ex: 250,00',
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () {
                        final text = precoController.text
                            .replaceAll('.', '')
                            .replaceAll(',', '.');
                        final value = double.tryParse(text);

                        if (value == null || value <= 0) {
                          Get.snackbar(
                            'Valor inválido',
                            'Informe um preço final válido.',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                          return;
                        }

                        Navigator.of(ctx).pop(value);
                      },
                      child: const Text('Confirmar'),
                    ),
                  ],
                );
              },
            );

            if (precoFinal != null) {
              try {
                // TODO: ajuste o nome do método conforme seu controller
                await OfertaController.enviarPrecoFinal(
                  serviceId: service.id!,
                  valorFinal: precoFinal,
                );

                Get.snackbar(
                  'Sucesso',
                  'Preço final enviado para o cliente.',
                  snackPosition: SnackPosition.BOTTOM,
                );
              } catch (e) {
                Get.snackbar(
                  'Erro',
                  'Não foi possível enviar o preço final. Tente novamente.',
                  snackPosition: SnackPosition.BOTTOM,
                );
              }
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: ConsColors.orange),
          child: const Text('Enviar Preço Final'),
        ),
      );
    } else if (status == 'awaiting_final_payment') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ConsColors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Aguardando aprovação do cliente',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ConsColors.blue,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    } else if (status == 'completed') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ConsColors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: ConsColors.green, size: 20),
            SizedBox(width: 8),
            Text(
              'Trabalho Concluído',
              style: TextStyle(
                color: ConsColors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () {
          Get.to(
            () => ServiceDetailPage(
              service: {
                'id': service.id,
                'title': service.titulo,
                'description': service.descricao,
                'status': service.status,
                'clienteId': service.clienteId,
              },
            ),
          );
        },
        child: const Text('Ver Detalhes'),
      ),
    );
  }
}
