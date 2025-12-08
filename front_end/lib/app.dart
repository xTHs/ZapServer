import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:front_end/features/authentication/screens/login/login.dart';
import 'package:front_end/features/authentication/screens/signup/signup.dart';
import 'package:front_end/features/authentication/screens/provider_signup/provider_signup.dart';
import 'package:front_end/features/authentication/screens/become_provider/become_provider_page.dart';
import 'package:front_end/features/authentication/screens/navigation/navigation_menu.dart';
import 'package:front_end/features/authentication/screens/make_services/make_service_page.dart';
import 'package:front_end/core/design_system/design_system.dart';
import 'package:front_end/utils/theme/theme_controller.dart';
import 'package:front_end/core/di/dependency_injection.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    DependencyInjection.init();
    final themeController = Get.put(ThemeController());

    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ZapTheme.light(),
        darkTheme: ZapTheme.dark(),
        themeMode: themeController.themeMode.value,
        initialRoute: _getInitialRoute(),
        getPages: [
          GetPage(name: LoginScreen.route, page: () => const LoginScreen()),
          GetPage(name: SignupScreen.route, page: () => const SignupScreen()),
          GetPage(name: ProviderSignupScreen.route, page: () => const ProviderSignupScreen()),
          GetPage(name: BecomeProviderPage.route, page: () => const BecomeProviderPage()),
          GetPage(name: NavigationMenu.route, page: () => const NavigationMenu()),
          GetPage(name: '/edit-service', page: () => const MakeServicePage()),
        ],
      ),
    );
  }

  String _getInitialRoute() {
    final storage = GetStorage();
    final accessToken = storage.read('access_token');

    return accessToken != null ? NavigationMenu.route : LoginScreen.route;
  }
}
