import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/models/service_model.dart';
import '../../../../core/design_system/design_system.dart';

class OrderCardHorizontal extends StatelessWidget {
  final ServiceModel order;

  const OrderCardHorizontal({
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
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                    fontSize: 10,
                    color: primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.descricao ?? 'Sem descrição',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (order.precoEstimado != null)
                Text(
                  'R\$ ${order.precoEstimado!.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Colors.green,
                  ),
                )
              else
                Text(
                  'Preço a combinar',
                  style: TextStyle(
                    fontSize: 12,
                    color: textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
