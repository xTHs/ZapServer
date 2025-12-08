import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/provider_order_model.dart';

class ProviderOrderCard extends StatelessWidget {
  final ProviderOrderModel order;
  final VoidCallback? onStartService;
  final VoidCallback? onCompleteService;
  final VoidCallback? onCancelService;

  const ProviderOrderCard({
    super.key,
    required this.order,
    this.onStartService,
    this.onCompleteService,
    this.onCancelService,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? Colors.grey[900] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final secondaryTextColor = isDark ? Colors.grey[400] : Colors.grey[600];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: backgroundColor,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Título e Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.service.titulo,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.categoryName,
                        style: TextStyle(
                          fontSize: 12,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(context),
              ],
            ),
            const SizedBox(height: 12),

            // Cliente e Endereço
            Row(
              children: [
                Icon(Icons.person_outline, size: 16, color: secondaryTextColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.clientName,
                    style: TextStyle(fontSize: 13, color: secondaryTextColor),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: secondaryTextColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.service.enderecoTexto ?? 'Endereço não informado',
                    style: TextStyle(fontSize: 13, color: secondaryTextColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Data e Hora
            Row(
              children: [
                Icon(Icons.schedule, size: 16, color: secondaryTextColor),
                const SizedBox(width: 8),
                Text(
                  _formatDateTime(order.service.horarioPrevisto ?? order.service.createdAt),
                  style: TextStyle(fontSize: 13, color: secondaryTextColor),
                ),
              ],
            ),

            // Preço (se disponível)
            if (order.service.precoEstimado != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.attach_money, size: 16, color: secondaryTextColor),
                  const SizedBox(width: 8),
                  Text(
                    'R\$ ${order.service.precoEstimado!.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ],

            // Mensagem de status especial
            if (order.isAwaitingClientConfirmation) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Aguardando confirmação do cliente',
                        style: TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Botões de ação
            const SizedBox(height: 12),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context) {
    Color badgeColor;
    Color textColor;

    if (order.isActive) {
      badgeColor = Colors.blue.withOpacity(0.1);
      textColor = Colors.blue;
    } else if (order.isCompleted) {
      badgeColor = Colors.green.withOpacity(0.1);
      textColor = Colors.green;
    } else {
      badgeColor = Colors.red.withOpacity(0.1);
      textColor = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        order.getStatusLabel(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    if (order.isCompleted || order.isCancelled) {
      return SizedBox.shrink();
    }

    if (order.isAwaitingClientConfirmation) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.05),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(Icons.hourglass_empty, size: 16, color: Colors.orange),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Aguardando confirmação do cliente',
                style: TextStyle(fontSize: 12, color: Colors.orange),
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        if (order.canCompleteService)
          Expanded(
            child: ElevatedButton(
              onPressed: onCompleteService,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: const Text(
                'Concluir',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ),
        if (order.canCompleteService) const SizedBox(width: 8),
        if (order.canCancelService)
          Expanded(
            child: OutlinedButton(
              onPressed: onCancelService,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: const Text(
                'Cancelar',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateToCheck = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (dateToCheck == today) {
      return 'Hoje às ${DateFormat('HH:mm').format(dateTime)}';
    } else if (dateToCheck == yesterday) {
      return 'Ontem às ${DateFormat('HH:mm').format(dateTime)}';
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
    }
  }
}
