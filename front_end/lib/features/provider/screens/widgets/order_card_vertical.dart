import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/models/service_model.dart';
import '../../../../core/design_system/design_system.dart';

class OrderCardVertical extends StatelessWidget {
  final ServiceModel order;

  const OrderCardVertical({
    super.key,
    required this.order,
  });

  String _getCategoryName(int? categoryId) {
    const categories = {
      1: 'Limpeza',
      2: 'Encanamento',
      3: 'Elétrica',
      4: 'Pintura',
      5: 'Carpintaria',
      6: 'Jardinagem',
      7: 'Reparos Gerais',
    };
    return categories[categoryId] ?? 'Serviço';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? ZapColors.darkSurface : ZapColors.lightSurface;
    final border = isDark ? ZapColors.darkBorder : ZapColors.lightBorder;
    final textPrimary = isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary;
    final textSecondary = isDark ? ZapColors.darkTextSecondary : ZapColors.lightTextSecondary;
    final primary = ZapColors.yellow;

    return GestureDetector(
      onTap: () {
        Get.toNamed('/service-detail', arguments: {'serviceId': order.id});
      },
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1),
          boxShadow: isDark
              ? null
              : [BoxShadow(color: ZapColors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _getCategoryName(order.categoriaId),
                      style: TextStyle(
                        fontSize: 11,
                        color: primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Disponível',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.green[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                order.titulo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                order.descricao ?? 'Sem descrição',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 14, color: textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      order.enderecoTexto ?? 'Localização não informada',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (order.precoEstimado != null)
                    Text(
                      'R\$ ${order.precoEstimado!.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: Colors.green,
                      ),
                    )
                  else
                    Text(
                      'Preço a combinar',
                      style: TextStyle(
                        fontSize: 13,
                        color: textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ElevatedButton(
                    onPressed: () {
                      Get.toNamed('/service-detail', arguments: {'serviceId': order.id});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: ZapColors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Ver detalhes',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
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
}
