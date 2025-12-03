import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/theme/app_colors.dart';
import '../../service_detail/service_detail_page.dart';
import '../../../../../features/services/controllers/service_controller.dart';

class ServiceCard extends StatelessWidget {
  final Map<String, dynamic> service;

  const ServiceCard({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final textTertiary = isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1),
      ),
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
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      service['title'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _getStatusColor(service['status'], isDark).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _getStatusColor(service['status'], isDark), width: 1),
                    ),
                    child: Text(
                      service['status'],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _getStatusColor(service['status'], isDark),
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, color: textSecondary, size: 20),
                    color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
                    onSelected: (value) => _handleMenuAction(context, value),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, color: primary, size: 18),
                            const SizedBox(width: 8),
                            Text('Editar', style: TextStyle(color: textPrimary)),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete_outline, color: AppColors.error, size: 18),
                            const SizedBox(width: 8),
                            Text('Deletar', style: TextStyle(color: textPrimary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                service['description'],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              if (service['address'] != null && service['address'].toString().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 16, color: textTertiary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          service['address'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: textTertiary),
                        ),
                      ),
                    ],
                  ),
                ),
              if (service['price'] != null)
                Row(
                  children: [
                    Text(
                      'R\$ ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                    ),
                    Text(
                      service['price'].toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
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

  Color _getStatusColor(String status, bool isDark) {
    switch (status.toLowerCase()) {
      case 'aberto':
      case 'pendente':
        return isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
      case 'em andamento':
      case 'aceito':
        return AppColors.warning;
      case 'concluido':
      case 'concluído':
        return AppColors.success;
      case 'cancelado':
        return AppColors.error;
      default:
        return isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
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
              child: const Text('Deletar', style: TextStyle(color: AppColors.error)),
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
}
