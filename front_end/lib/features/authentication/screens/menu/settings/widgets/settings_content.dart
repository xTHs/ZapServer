import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../../../../common/widgets/base/flat_tile.dart';
import '../../../../controllers/auth_controller.dart';
import 'notification_tile.dart';

class SettingsContent extends StatelessWidget {
  const SettingsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const NotificationTile(),
        const SizedBox(height: 16),
        FlatTile(
          icon: Icons.delete_outline,
          title: TTexts.deleteAccount,
          textColor: ConsColors.red,
          onTap: () => _showDeleteAccountDialog(context),
        ),
      ],
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(TTexts.deleteAccount),
        content: const Text(TTexts.deleteAccountConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(TTexts.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showPasswordConfirmationDialog(context);
            },
            child: const Text(
              TTexts.delete,
              style: TextStyle(color: ConsColors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showPasswordConfirmationDialog(BuildContext context) {
    final TextEditingController passwordController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Esta ação não pode ser desfeita. Digite sua senha para confirmar:'),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Senha',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              if (passwordController.text.isNotEmpty) {
                Navigator.pop(context);
                final authController = Get.find<AuthController>();
                await authController.deleteAccount();
              } else {
                Get.snackbar(
                  'Erro',
                  'Digite sua senha para confirmar',
                  backgroundColor: ConsColors.red,
                  colorText: ConsColors.white,
                );
              }
            },
            child: const Text(
              'Excluir Conta',
              style: TextStyle(color: ConsColors.red),
            ),
          ),
        ],
      ),
    );
  }
}