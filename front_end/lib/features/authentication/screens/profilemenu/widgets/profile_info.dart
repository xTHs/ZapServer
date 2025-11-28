import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:get/get.dart';
import '../../../controllers/auth_controller.dart';
import '../../../../../common/widgets/base/rounded_container.dart';

class ProfileInfo extends StatelessWidget {
  const ProfileInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    
    return RoundedContainer(
      width: double.infinity,
      color: ConsColors.white,
      radius: 0,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: ConsColors.profileAvatarBg,
            child: Icon(
              Icons.person_outline,
              size: 30,
              color: ConsColors.blackText,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Obx(() {
              final user = authController.user.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.nome ?? 'Usuário',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: ConsColors.blackText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.telefone ?? 'Número de telefone',
                    style: TextStyle(
                      fontSize: 13,
                      color: ConsColors.textGrey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user?.email ?? 'email@exemplo.com',
                    style: const TextStyle(
                      fontSize: 12,
                      color: ConsColors.textGrey,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}