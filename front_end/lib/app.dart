import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:front_end/features/authentication/screens/login/login.dart';
import 'package:front_end/features/authentication/screens/signup/signup.dart';
import 'package:front_end/features/authentication/screens/provider_signup/provider_signup.dart';
import 'package:front_end/features/authentication/screens/become_provider/become_provider_page.dart';
import 'package:front_end/features/authentication/screens/navigation/navigation_menu.dart';
import 'package:front_end/utils/theme/theme.dart';
import 'package:front_end/features/authentication/controllers/auth_controller.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    // Inicializar o AuthController
    Get.put(AuthController());
    
    return GetMaterialApp( 
      debugShowCheckedModeBanner: false,
      theme: TAppTheme.lightTheme,
      initialRoute: _getInitialRoute(),
      getPages: [
        GetPage(name: LoginScreen.route, page: () => const LoginScreen()),
        GetPage(name: SignupScreen.route, page: () => const SignupScreen()),
        GetPage(name: ProviderSignupScreen.route, page: () => const ProviderSignupScreen()),
        GetPage(name: BecomeProviderPage.route, page: () => const BecomeProviderPage()),
        GetPage(name: NavigationMenu.route, page: () => const NavigationMenu()),
      ],
    );
  }

  String _getInitialRoute() {
    final storage = GetStorage();
    final accessToken = storage.read('access_token');
    
    // Se tem token, vai para a tela principal, senão vai para login
    return accessToken != null ? NavigationMenu.route : LoginScreen.route;
  }
}
