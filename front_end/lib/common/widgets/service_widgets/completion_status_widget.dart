import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';

class CompletionStatusWidget extends StatelessWidget {
  final bool clienteConfirmou;
  final bool prestadorConfirmou;
  final String status;
  final DateTime? clienteConcluiuEm;
  final DateTime? prestadorConcluiuEm;

  const CompletionStatusWidget({
    super.key,
    required this.clienteConfirmou,
    required this.prestadorConfirmou,
    required this.status,
    this.clienteConcluiuEm,
    this.prestadorConcluiuEm,
  });

  bool get _isCompleted => clienteConfirmou && prestadorConfirmou;
  bool get _isInProgress => status == 'in_progress';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!_isInProgress) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(ZapSpacing.m),
      decoration: BoxDecoration(
        color: isDark ? ZapColors.darkSurface : ZapColors.lightSurface,
        borderRadius: BorderRadius.circular(ZapRadius.m),
        border: Border.all(
          color: _isCompleted
              ? Colors.green.withOpacity(0.3)
              : Colors.orange.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _isCompleted ? Icons.check_circle : Icons.hourglass_bottom,
                color: _isCompleted ? Colors.green : Colors.orange,
                size: 20,
              ),
              SizedBox(width: ZapSpacing.m),
              Expanded(
                child: Text(
                  _isCompleted ? 'Pedido Concluído' : 'Aguardando Confirmações',
                  style: ZapTypography.labelMedium.copyWith(
                    color: _isCompleted ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: ZapSpacing.m),
          _buildPartyStatus('Prestador', prestadorConfirmou, prestadorConcluiuEm),
          SizedBox(height: ZapSpacing.s),
          _buildPartyStatus('Cliente', clienteConfirmou, clienteConcluiuEm),
          if (!_isCompleted) ...{
            SizedBox(height: ZapSpacing.m),
            _buildWaitingMessage(),
          },
        ],
      ),
    );
  }

  Widget _buildPartyStatus(String label, bool confirmed, DateTime? confirmedAt) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: confirmed ? Colors.green : Colors.grey[300],
            border: Border.all(
              color: confirmed ? Colors.green : Colors.grey[400]!,
              width: 2,
            ),
          ),
          child: confirmed
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : null,
        ),
        SizedBox(width: ZapSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: ZapTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (confirmed && confirmedAt != null)
                Text(
                  _formatTime(confirmedAt),
                  style: ZapTypography.bodySmall.copyWith(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                )
              else
                Text(
                  'Pendente',
                  style: ZapTypography.bodySmall.copyWith(
                    color: Colors.orange,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWaitingMessage() {
    String message;
    if (!prestadorConfirmou && !clienteConfirmou) {
      message = 'Ambas as partes precisam confirmar a conclusão';
    } else if (!prestadorConfirmou) {
      message = 'Aguardando confirmação do prestador';
    } else {
      message = 'Aguardando sua confirmação';
    }

    return Container(
      padding: EdgeInsets.all(ZapSpacing.m),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(ZapRadius.s),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: Colors.orange),
          SizedBox(width: ZapSpacing.m),
          Expanded(
            child: Text(
              message,
              style: ZapTypography.bodySmall.copyWith(
                color: Colors.orange[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Agora';
    } else if (difference.inHours < 1) {
      return 'há ${difference.inMinutes}m';
    } else if (difference.inDays < 1) {
      return 'há ${difference.inHours}h';
    } else {
      return '${dateTime.day}/${dateTime.month}';
    }
  }
}
