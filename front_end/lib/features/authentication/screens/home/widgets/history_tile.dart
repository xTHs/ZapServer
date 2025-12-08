import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';

class HistoryTile extends StatelessWidget {
  const HistoryTile({
    super.key,
    this.title = 'Serviço',
    this.description,
    this.status = '',
    this.onTap,
  });

  final String title;
  final String? description;
  final String status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ConsColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ConsColors.lightGray),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getStatusColor().withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getStatusIcon(),
                color: _getStatusColor(),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: ConsColors.blackText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (description != null && description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      description!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: ConsColors.gray,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: ConsColors.gray,
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor() {
    if (status == 'completed') return ConsColors.green;
    if (status == 'cancelled') return ConsColors.red;
    return ConsColors.gray;
  }

  IconData _getStatusIcon() {
    if (status == 'completed') return Icons.check_circle;
    if (status == 'cancelled') return Icons.cancel;
    return Icons.work_outline;
  }
}