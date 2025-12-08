import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/design_system/design_system.dart';
import '../../../../../features/services/models/service_model.dart';
import '../../../../../features/services/controllers/service_controller.dart';
import '../../../../../features/authentication/controllers/auth_controller.dart';
import '../../../../../common/widgets/service_widgets/completion_status_widget.dart';

class ServiceActions extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback onStatusChanged;

  const ServiceActions({
    super.key,
    required this.service,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final serviceController = Get.find<ServiceController>();
    final userType = authController.user.value?.tipo ?? 'cliente';

    return Obx(() {
      final isLoading = serviceController.isLoading;

      return Column(
        children: [
          // Status de conclusão (apenas em in_progress)
          CompletionStatusWidget(
            clienteConfirmou: service.clienteConcluiu,
            prestadorConfirmou: service.prestadorConcluiu,
            status: service.status,
            clienteConcluiuEm: service.clienteConcluiuEm,
            prestadorConcluiuEm: service.prestadorConcluiuEm,
          ),
          if (service.status == 'in_progress') SizedBox(height: ZapSpacing.l),
          
          // Ações específicas por tipo de usuário
          if (userType == 'prestador') ...{
            _buildProviderActions(context, service, userType, isLoading, serviceController, onStatusChanged),
          } else ...{
            _buildClientActions(context, service, userType, isLoading, serviceController, onStatusChanged),
          },
        ],
      );
    });
  }

  Widget _buildProviderActions(
    BuildContext context,
    ServiceModel service,
    String userType,
    bool isLoading,
    ServiceController controller,
    VoidCallback onStatusChanged,
  ) {
    return Column(
      children: [
        if (service.status == 'open' || service.status == 'assigned') ...{
          _buildButton(
            context,
            label: 'Iniciar Serviço',
            icon: Icons.play_arrow,
            color: Colors.blue,
            isLoading: isLoading,
            onPressed: () => _handleStartService(context, service, controller, onStatusChanged),
          ),
          SizedBox(height: ZapSpacing.m),
        },
        if (service.status == 'in_progress' && !service.prestadorConcluiu) ...{
          _buildButton(
            context,
            label: 'Confirmar Conclusão',
            icon: Icons.check,
            color: Colors.green,
            isLoading: isLoading,
            onPressed: () => _handleCompleteService(context, service, userType, controller, onStatusChanged),
          ),
          SizedBox(height: ZapSpacing.m),
        },
        if (service.canCancel()) ...{
          _buildButton(
            context,
            label: 'Cancelar Serviço',
            icon: Icons.close,
            color: Colors.red,
            isLoading: isLoading,
            onPressed: () => _showCancelConfirmation(context, service, userType, controller, onStatusChanged),
            outlined: true,
          ),
        },
      ],
    );
  }

  Widget _buildClientActions(
    BuildContext context,
    ServiceModel service,
    String userType,
    bool isLoading,
    ServiceController controller,
    VoidCallback onStatusChanged,
  ) {
    final canConfirm = service.status == 'in_progress' && !service.clienteConcluiu;
    final canCancel = service.canCancel();

    return Column(
      children: [
        if (canConfirm) ...{
          _buildConfirmationCard(context, service),
          SizedBox(height: ZapSpacing.m),
          _buildButton(
            context,
            label: 'Confirmar Conclusão',
            icon: Icons.check,
            color: Colors.green,
            isLoading: isLoading,
            onPressed: () => _handleCompleteService(context, service, userType, controller, onStatusChanged),
          ),
          SizedBox(height: ZapSpacing.m),
        },
        if (canCancel) ...{
          _buildButton(
            context,
            label: 'Cancelar Pedido',
            icon: Icons.close,
            color: Colors.red,
            isLoading: isLoading,
            onPressed: () => _showCancelConfirmation(context, service, userType, controller, onStatusChanged),
            outlined: true,
          ),
        },
        if (!canConfirm && !canCancel) ...{
          _buildCompletedCard(context),
        },
      ],
    );
  }

  Widget _buildConfirmationCard(BuildContext context, ServiceModel service) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(ZapSpacing.m),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(ZapRadius.m),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.green, size: 20),
          SizedBox(width: ZapSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pronto para confirmar?',
                  style: ZapTypography.labelMedium.copyWith(color: Colors.green),
                ),
                SizedBox(height: ZapSpacing.xs),
                Text(
                  service.prestadorConcluiu
                      ? 'O prestador já confirmou. Confirme para finalizar o pedido.'
                      : 'Confirme quando o serviço estiver concluído.',
                  style: ZapTypography.bodySmall.copyWith(
                    color: isDark ? ZapColors.darkTextSecondary : ZapColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(ZapSpacing.m),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(ZapRadius.m),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 20),
          SizedBox(width: ZapSpacing.m),
          Expanded(
            child: Text(
              'Pedido concluído com sucesso!',
              style: ZapTypography.labelMedium.copyWith(color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required bool isLoading,
    required VoidCallback onPressed,
    bool outlined = false,
  }) {
    if (outlined) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: isLoading ? null : onPressed,
          icon: isLoading ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(icon),
          label: Text(isLoading ? 'Processando...' : label),
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            side: BorderSide(color: color),
            padding: EdgeInsets.symmetric(vertical: ZapSpacing.m),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(icon),
        label: Text(isLoading ? 'Processando...' : label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: ZapSpacing.m),
        ),
      ),
    );
  }

  void _handleStartService(
    BuildContext context,
    ServiceModel service,
    ServiceController controller,
    VoidCallback onStatusChanged,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Iniciar Serviço'),
        content: const Text('Tem certeza que deseja iniciar este serviço?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await controller.updateService(service.id, {'status': 'in_progress'});
              onStatusChanged();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Serviço iniciado!')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Iniciar'),
          ),
        ],
      ),
    );
  }

  void _handleCompleteService(
    BuildContext context,
    ServiceModel service,
    String userType,
    ServiceController controller,
    VoidCallback onStatusChanged,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Conclusão'),
        content: Text(
          userType == 'prestador'
              ? 'Confirmar que você concluiu o serviço?'
              : 'Confirmar que o serviço foi concluído satisfatoriamente?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await controller.completeService(service.id, userType);
              onStatusChanged();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Conclusão confirmada!')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _showCancelConfirmation(
    BuildContext context,
    ServiceModel service,
    String userType,
    ServiceController controller,
    VoidCallback onStatusChanged,
  ) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Tem certeza que deseja cancelar este ${userType == 'prestador' ? 'serviço' : 'pedido'}?'),
            SizedBox(height: ZapSpacing.m),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                hintText: 'Motivo (opcional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(ZapRadius.m)),
                contentPadding: EdgeInsets.all(ZapSpacing.m),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Manter'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await controller.cancelService(service.id, userType, reasonController.text);
              onStatusChanged();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cancelado')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }
}
