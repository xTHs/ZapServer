import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/design_system/design_system.dart';
import '../../../../payment/controllers/payment_method_controller.dart';
import 'add_card_page.dart';

class CardsPage extends StatelessWidget {
  const CardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PaymentMethodController());
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary = isDark ? ZapColors.darkTextSecondary : ZapColors.lightTextSecondary;

    return Scaffold(
      appBar: const ZapAppBar(title: 'Cartões'),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const ZapLoading();
        }

        if (controller.errorMessage.value != null) {
          return ZapEmptyState(
            icon: Icons.error_outline,
            title: 'Erro ao carregar',
            subtitle: controller.errorMessage.value,
            actionText: 'Tentar novamente',
            onAction: () => controller.loadPaymentMethods(),
          );
        }

        if (controller.paymentMethods.isEmpty) {
          return ZapEmptyState(
            icon: Icons.credit_card_outlined,
            title: 'Nenhum cartão cadastrado',
            subtitle: 'Adicione cartões para facilitar seus pagamentos',
            actionText: 'Adicionar Cartão',
            onAction: () => Get.to(() => const AddCardPage()),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(ZapSpacing.m),
          itemCount: controller.paymentMethods.length,
          itemBuilder: (context, index) {
            final method = controller.paymentMethods[index];
            final isCard = method['type'] == 'credit_card';

            return ZapCard(
              margin: EdgeInsets.only(bottom: ZapSpacing.m),
              child: ListTile(
                leading: Icon(
                  isCard ? Icons.credit_card : Icons.pix,
                  color: ZapColors.yellow,
                  size: 32,
                ),
                title: Text(
                  isCard ? '**** **** **** ${method['last4']}' : method['pix_key'],
                  style: ZapTypography.bodyLarge,
                ),
                subtitle: Text(
                  isCard ? method['holder_name'] ?? '' : 'PIX',
                  style: ZapTypography.bodySmall.copyWith(color: textSecondary),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: ZapColors.error),
                  onPressed: () => _confirmDelete(context, controller, method['id']),
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const AddCardPage()),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, PaymentMethodController controller, int id) {
    Get.dialog(
      AlertDialog(
        title: const Text('Remover método'),
        content: const Text('Deseja realmente remover este método de pagamento?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deletePaymentMethod(id);
            },
            child: const Text('Remover', style: TextStyle(color: ZapColors.error)),
          ),
        ],
      ),
    );
  }
}
