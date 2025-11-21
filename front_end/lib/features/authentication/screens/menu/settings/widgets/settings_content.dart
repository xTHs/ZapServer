import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../../../../common/widgets/base/flat_tile.dart';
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
              // TODO: Implementar exclusão da conta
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
}