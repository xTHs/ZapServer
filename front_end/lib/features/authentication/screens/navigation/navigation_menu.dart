import 'package:front_end/features/authentication/screens/home/home_page.dart';
import 'package:front_end/features/authentication/screens/search/search_page.dart';
import 'package:front_end/features/authentication/screens/profilemenu/profile_page.dart';
import 'package:front_end/features/authentication/screens/provider_orders/provider_orders_page.dart';
import 'package:front_end/features/authentication/screens/services/service_page.dart';
import 'package:front_end/features/authentication/controllers/auth_controller.dart';
import 'package:front_end/features/home/controllers/home_controller.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});
  static const String route = '/navigation';

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationController());
    // Inicializar HomeController
    Get.find<HomeController>();
    
    return Scaffold(
      bottomNavigationBar: Obx(
        () => Theme(
          data: Theme.of(context).copyWith(
            navigationBarTheme: NavigationBarThemeData(
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                return TextStyle(color: ConsColors.blackText, fontSize: 12);
              }),
            ),
          ),
          child: NavigationBar(
            height: 80,
            elevation: 0,
            selectedIndex: controller.selectedIndex.value,
            onDestinationSelected: (index) => controller.selectedIndex.value = index,
            backgroundColor: ConsColors.primary,
            indicatorColor: ConsColors.blackText.withValues(alpha: 0.2),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: controller.destinations,
          ),
        ),
      ),
      body: Obx(() => controller.screens[controller.selectedIndex.value]),
    );
  }
}

class NavigationController extends GetxController {
  final RxInt selectedIndex = 0.obs;
  final AuthController authController = Get.find<AuthController>();

  List<Widget> get screens {
    final userType = authController.user.value?.tipo;
    
    if (userType == 'prestador') {
      return [
        const HomePage(),
        const SearchScreen(),
        const ProviderOrdersPage(),
        const ProfileScreen(),
      ];
    } else {
      return [
        const HomePage(),
        const SearchScreen(),
        const ServicePage(),
        const ProfileScreen(),
      ];
    }
  }

  List<NavigationDestination> get destinations {
    final userType = authController.user.value?.tipo;
    
    if (userType == 'prestador') {
      return [
        NavigationDestination(
          icon: Icon(Iconsax.home, color: ConsColors.blackText),
          label: TTexts.home,
        ),
        NavigationDestination(
          icon: Icon(Icons.search, color: ConsColors.blackText),
          label: TTexts.searchTab,
        ),
        NavigationDestination(
          icon: Icon(Icons.assignment, color: ConsColors.blackText),
          label: 'Pedidos',
        ),
        NavigationDestination(
          icon: Icon(Iconsax.user, color: ConsColors.blackText),
          label: TTexts.profile,
        ),
      ];
    } else {
      return [
        NavigationDestination(
          icon: Icon(Iconsax.home, color: ConsColors.blackText),
          label: TTexts.home,
        ),
        NavigationDestination(
          icon: Icon(Icons.search, color: ConsColors.blackText),
          label: TTexts.searchTab,
        ),
        NavigationDestination(
          icon: Icon(Icons.work_outline, color: ConsColors.blackText),
          label: 'Meus Pedidos',
        ),
        NavigationDestination(
          icon: Icon(Iconsax.user, color: ConsColors.blackText),
          label: TTexts.profile,
        ),
      ];
    }
  }
}
