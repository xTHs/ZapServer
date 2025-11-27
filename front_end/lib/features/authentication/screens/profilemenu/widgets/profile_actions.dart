import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'profile_tile.dart';
import '../../../../../common/widgets/base/rounded_container.dart';
import '../../../../../common/widgets/base/base_divider.dart';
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
    return RoundedContainer(
      width: double.infinity,
      color: ConsColors.white,
      radius: 0,
      child: Column(
        children: [
          // --------- Bloco 1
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
          
          const BaseDivider(indent: 56),
          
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
          
          const BaseDivider(indent: 56),
          
          ProfileTile(
            icon: Icons.star_border,
            title: TTexts.avaliation,
            onTap: () {}, // TODO: Implementar tela
          ),
          
          const BaseDivider(indent: 56),
          
          ProfileTile(
            icon: Icons.credit_card_outlined,
            title: TTexts.creditCards,
            onTap: () {}, // TODO: Implementar tela
          ),
          
          const BaseDivider(indent: 56),
          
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

          /// Barra separadora cinza entre os blocos
          RoundedContainer(
            height: 12,
            color: ConsColors.lightGray,
            radius: 0,
            child: const SizedBox(),
          ),

          // --------- Bloco 2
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
          
          const BaseDivider(indent: 56),
          
          GetBuilder<AuthController>(
            builder: (authController) {
              final userType = authController.user.value?.tipo;
              
              if (userType == 'prestador') {
                return ProfileTile(
                  icon: Icons.person_outline,
                  title: 'Voltar a ser Cliente',
                  textColor: ConsColors.primary,
                  onTap: () => authController.becomeClient(),
                );
              } else {
                return ProfileTile(
                  icon: Icons.groups_outlined,
                  title: TTexts.workWithUs,
                  textColor: ConsColors.primary,
                  onTap: () => Navigator.pushNamed(context, '/become-provider'),
                );
              }
            },
          ),
          
          const BaseDivider(indent: 56),
          ProfileTile(
            icon: Icons.chat_bubble_outline,
            title: TTexts.talkWithUs,
            onTap: () => Navigator.push
              (context,
              MaterialPageRoute(
              builder: (context) => const ContactPage(),
              ),
            ),
          ),

          const BaseDivider(indent: 56),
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
          const BaseDivider(indent: 56),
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

          /// Barra separadora antes do sair
          RoundedContainer(
            height: 12,
            color: ConsColors.lightGray,
            radius: 0,
            child: const SizedBox(),
          ),

          ProfileTile(
            icon: Icons.logout,
            title: TTexts.exit,
            textColor: ConsColors.red,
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