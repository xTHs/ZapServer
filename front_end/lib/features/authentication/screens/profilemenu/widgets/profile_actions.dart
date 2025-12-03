import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/theme/app_colors.dart';
import 'package:front_end/utils/theme/theme_controller.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'profile_tile.dart';
import '../../menu/edit_profile/edit_profile_page.dart';
import '../../menu/edit_phone/edit_phone_page.dart';
import '../../menu/settings/settings_page.dart';
import '../../menu/history/history_page.dart';
import '../../menu/terms/terms_page.dart';
import '../../menu/privacy/privacy_page.dart';
import '../../menu/contact/contact_page.dart';
import '../../../controllers/auth_controller.dart';

class ProfileActions extends StatelessWidget {
  const ProfileActions({super.key, this.onLogout});

  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: AppColors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Text(
                  'CONTA',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          ProfileTile(
            icon: Icons.edit_outlined,
            title: TTexts.editProfile,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EditProfilePage(),
              ),
            ),
          ),
          Divider(height: 1, color: border, indent: 54, endIndent: 16),
          ProfileTile(
            icon: Icons.smartphone_outlined,
            title: TTexts.editPhone,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EditPhonePage(),
              ),
            ),
          ),
          Divider(height: 1, color: border, indent: 54, endIndent: 16),
          ProfileTile(
            icon: Icons.star_border,
            title: TTexts.avaliation,
            onTap: () {},
          ),
          Divider(height: 1, color: border, indent: 54, endIndent: 16),
          ProfileTile(
            icon: Icons.credit_card_outlined,
            title: TTexts.creditCards,
            onTap: () {},
          ),
          Divider(height: 1, color: border, indent: 54, endIndent: 16),
          ProfileTile(
            icon: Icons.history,
            title: TTexts.history,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const HistoryPage(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 8,
            color: bgColor,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Text(
                  'CONFIGURAÇÕES',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          ProfileTile(
            icon: isDark ? Icons.light_mode : Icons.dark_mode,
            title: isDark ? 'Tema Claro' : 'Tema Escuro',
            onTap: () => ThemeController.instance.toggleTheme(),
          ),
          Divider(height: 1, color: border, indent: 54, endIndent: 16),
          ProfileTile(
            icon: Icons.settings_outlined,
            title: TTexts.settings,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SettingsPage(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 8,
            color: bgColor,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Text(
                  'AJUDA',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          Obx(() {
            final authController = Get.find<AuthController>();
            final userType = authController.user.value?.tipo;
            
            if (userType == 'prestador') {
              return ProfileTile(
                icon: Icons.person_outline,
                title: 'Voltar a ser Cliente',
                textColor: primary,
                onTap: () => authController.becomeClient(),
              );
            } else {
              return ProfileTile(
                icon: Icons.groups_outlined,
                title: TTexts.workWithUs,
                textColor: primary,
                onTap: () => Navigator.pushNamed(context, '/become-provider'),
              );
            }
          }),
          Divider(height: 1, color: border, indent: 54, endIndent: 16),
          ProfileTile(
            icon: Icons.chat_bubble_outline,
            title: TTexts.talkWithUs,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ContactPage(),
              ),
            ),
          ),
          Divider(height: 1, color: border, indent: 54, endIndent: 16),
          ProfileTile(
            icon: Icons.article_outlined,
            title: TTexts.termsAndConditions,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const TermsPage(),
              ),
            ),
          ),
          Divider(height: 1, color: border, indent: 54, endIndent: 16),
          ProfileTile(
            icon: Icons.privacy_tip_outlined,
            title: TTexts.privacyPolicy,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PrivacyPage(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 8,
            color: bgColor,
          ),
          const SizedBox(height: 16),
          ProfileTile(
            icon: Icons.logout,
            title: TTexts.exit,
            textColor: AppColors.error,
            onTap: () {
              onLogout?.call();
              Navigator.of(context)
                  .pushNamedAndRemoveUntil('/login', (route) => false);
            },
          ),
        ],
      ),
    );
  }
}
