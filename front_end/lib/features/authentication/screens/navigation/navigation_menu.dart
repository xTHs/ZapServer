import 'package:front_end/features/authentication/screens/home/home_page.dart';
import 'package:front_end/features/authentication/screens/search/search_page.dart';
import 'package:front_end/features/authentication/screens/services/service_page.dart';
import 'package:front_end/features/authentication/screens/profilemenu/profile_page.dart';
import 'package:front_end/features/authentication/screens/open_orders/open_orders_page.dart';
import 'package:front_end/features/provider/screens/provider_orders_page.dart';
import 'package:front_end/features/provider/screens/provider_search_page.dart';
import 'package:front_end/features/authentication/controllers/auth_controller.dart';
import 'package:front_end/features/home/controllers/home_controller.dart';
import 'package:front_end/utils/theme/app_colors.dart';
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
    Get.find<HomeController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      bottomNavigationBar: Obx(
        () => Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkBackground : AppColors.white,
            border: Border(top: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, width: 1)),
          ),
          child: NavigationBar(
            height: 70,
            elevation: 0,
            selectedIndex: controller.selectedIndex.value,
            onDestinationSelected: (index) => controller.selectedIndex.value = index,
            backgroundColor: Colors.transparent,
            indicatorColor: isDark ? AppColors.darkPrimary.withOpacity(0.15) : AppColors.lightPrimary.withOpacity(0.15),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: controller.getDestinations(isDark),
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
      return [const HomePage(), const ProviderSearchPage(), const ProviderOrdersPage(), const ProfileScreen()];
    } else {
      return [const HomePage(), const SearchScreen(), const ServicePage(), const ProfileScreen()];
    }
  }

  List<NavigationDestination> getDestinations(bool isDark) {
    final userType = authController.user.value?.tipo;
    final inactiveColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextTertiary;
    final activeColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    if (userType == 'prestador') {
      return [
        NavigationDestination(
          icon: Icon(Iconsax.home, color: inactiveColor),
          selectedIcon: Icon(Iconsax.home, color: activeColor),
          label: TTexts.home,
        ),
        NavigationDestination(
          icon: Icon(Icons.search, color: inactiveColor),
          selectedIcon: Icon(Icons.search, color: activeColor),
          label: TTexts.searchTab,
        ),
        NavigationDestination(
          icon: Icon(Icons.assignment, color: inactiveColor),
          selectedIcon: Icon(Icons.assignment, color: activeColor),
          label: 'Pedidos',
        ),
        NavigationDestination(
          icon: Icon(Iconsax.user, color: inactiveColor),
          selectedIcon: Icon(Iconsax.user, color: activeColor),
          label: TTexts.profile,
        ),
      ];
    } else {
      return [
        NavigationDestination(
          icon: Icon(Iconsax.home, color: inactiveColor),
          selectedIcon: Icon(Iconsax.home, color: activeColor),
          label: TTexts.home,
        ),
        NavigationDestination(
          icon: Icon(Icons.search, color: inactiveColor),
          selectedIcon: Icon(Icons.search, color: activeColor),
          label: TTexts.searchTab,
        ),
        NavigationDestination(
          icon: Icon(Icons.work_outline, color: inactiveColor),
          selectedIcon: Icon(Icons.work_outline, color: activeColor),
          label: TTexts.servicesTab,
        ),
        NavigationDestination(
          icon: Icon(Iconsax.user, color: inactiveColor),
          selectedIcon: Icon(Iconsax.user, color: activeColor),
          label: TTexts.profile,
        ),
      ];
    }
  }
}
