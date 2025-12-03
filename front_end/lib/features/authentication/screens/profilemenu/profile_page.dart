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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ListView(
        padding: EdgeInsets.fromLTRB(0, topPadding + 12, 0, kBottomNavigationBarHeight + bottomInset + 12),
        children: [
          const ProfileHeader(),
          const SizedBox(height: 16),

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
