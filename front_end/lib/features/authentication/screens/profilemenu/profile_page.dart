import 'package:front_end/utils/constants/colors.dart';
import 'widgets/profile_actions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import 'widgets/profile_header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).viewPadding.top;
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;

    return Scaffold(
      backgroundColor: ConsColors.background,
      body: ListView(
        padding: EdgeInsets.fromLTRB(0, topPadding + 12, 0, kBottomNavigationBarHeight + bottomInset + 12),
        children: [
          /// CARD branco com cabeçalho do usuário
          const ProfileHeader(),
          const SizedBox(height: 16),

          /// CARD branco com as ações (lista densa + divisores)
          ProfileActions(
            onLogout: () {
              final authController = Get.find<AuthController>();
              authController.logout();
            },
          ),
        ],
      ),
    );
  }
}
