import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../features/services/models/service_model.dart';
import '../../../../features/services/controllers/service_controller.dart';
import '../../../../features/chat/screens/chat_page.dart';
import 'widgets/service_actions.dart';

class ServiceDetailPage extends StatefulWidget {
  final ServiceModel service;

  const ServiceDetailPage({super.key, required this.service});

  @override
  State<ServiceDetailPage> createState() => _ServiceDetailPageState();
}

class _ServiceDetailPageState extends State<ServiceDetailPage> {
  late ServiceModel _currentService;

  @override
  void initState() {
    super.initState();
    _currentService = widget.service;
  }

  void _refreshService() async {
    final controller = Get.find<ServiceController>();
    final updated = await controller.getServiceById(_currentService.id);
    if (updated != null) {
      setState(() {
        _currentService = updated;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: ZapAppBar(
        title: 'Detalhes do Pedido',
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => Get.to(() => ChatPage(
              serviceId: _currentService.id,
              serviceTitle: _currentService.titulo,
            )),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(context, value),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, color: Theme.of(context).primaryColor),
                    const SizedBox(width: 8),
                    const Text('Editar'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                    const SizedBox(width: 8),
                    const Text('Deletar'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(ZapSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _currentService.titulo,
              style: ZapTypography.displayMedium.copyWith(
                color: isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary,
              ),
            ),
            SizedBox(height: ZapSpacing.m),
            Container(
              padding: EdgeInsets.symmetric(horizontal: ZapSpacing.m, vertical: ZapSpacing.s),
              decoration: BoxDecoration(
                color: _getStatusColor(_currentService.status),
                borderRadius: BorderRadius.circular(ZapRadius.l),
              ),
              child: Text(
                _currentService.getStatusLabel(),
                style: ZapTypography.labelMedium.copyWith(color: Colors.white),
              ),
            ),
            SizedBox(height: ZapSpacing.l),
            Divider(color: isDark ? ZapColors.darkBorder : ZapColors.lightBorder),
            SizedBox(height: ZapSpacing.m),
            _buildInfoRow(context, Icons.description, 'Descrição', _currentService.descricao ?? 'N/A'),
            SizedBox(height: ZapSpacing.m),
            if (_currentService.enderecoTexto != null && _currentService.enderecoTexto!.isNotEmpty) ...[
              _buildInfoRow(context, Icons.location_on, 'Endereço', _currentService.enderecoTexto!),
              SizedBox(height: ZapSpacing.m),
            ],
            if (_currentService.precoEstimado != null) ...[
              _buildInfoRow(context, Icons.attach_money, 'Preço Estimado',
                  'R\$ ${_currentService.precoEstimado!.toStringAsFixed(2)}'),
              SizedBox(height: ZapSpacing.m),
            ],
            _buildInfoRow(context, Icons.calendar_today, 'Criado em', _formatDate(_currentService.createdAt)),
            SizedBox(height: ZapSpacing.l),
            Divider(color: isDark ? ZapColors.darkBorder : ZapColors.lightBorder),
            SizedBox(height: ZapSpacing.l),
            ServiceActions(
              service: _currentService,
              onStatusChanged: _refreshService,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary;
    final textSecondary = isDark ? ZapColors.darkTextSecondary : ZapColors.lightTextSecondary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: ZapColors.yellow),
        SizedBox(width: ZapSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: ZapTypography.labelMedium.copyWith(color: textSecondary)),
              SizedBox(height: ZapSpacing.xs),
              Text(value, style: ZapTypography.bodyMedium.copyWith(color: textPrimary)),
            ],
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'open':
        return Colors.blue;
      case 'assigned':
        return Colors.orange;
      case 'in_progress':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _handleMenuAction(BuildContext context, String action) async {
    if (action == 'edit') {
      final controller = Get.find<ServiceController>();
      final fullService = await controller.getServiceById(_currentService.id);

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
          _refreshService();
        }
      }
    } else if (action == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmar exclusão'),
          content: const Text('Deseja realmente deletar este pedido?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Deletar', style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          ],
        ),
      );

      if (confirm == true && context.mounted) {
        final controller = Get.find<ServiceController>();
        await controller.deleteService(_currentService.id);
        if (context.mounted) Get.back(result: true);
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} às ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
