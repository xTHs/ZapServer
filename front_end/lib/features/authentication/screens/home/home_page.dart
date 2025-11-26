import 'package:front_end/common/widgets/search_bar/custom_search_bar.dart';
import 'widgets/promo_banner.dart';
import 'widgets/categories_section.dart';
import 'widgets/history_section.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../home/controllers/home_controller.dart';
import '../../controllers/auth_controller.dart';
import '../become_provider/become_provider_page.dart';
import '../search/search_page.dart';
import '../open_orders/open_orders_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final homeController = Get.find<HomeController>();
    final authController = Get.find<AuthController>();
    final isPrestador = authController.user.value?.tipo == 'prestador';

    return Scaffold(
      backgroundColor: ConsColors.background,
      drawer: _buildDrawer(context),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => homeController.loadHomeData(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            children: [
              /// Search / top bar
              CustomSearchBar(
                hintText: TTexts.search,
                onMenuTap: () => Scaffold.of(context).openDrawer(),
                onChanged: (value) {},
                onSubmitted: (value) {
                  Get.to(() => const SearchScreen(), arguments: {'query': value});
                },
              ),
              const SizedBox(height: 20),

              /// Banner
              if (!isPrestador)
                PromoBanner(
                  title: TTexts.workWithUsTitle,
                  subtitle: TTexts.workWithUsSubtitle,
                  onTap: () => Get.to(() => const BecomeProviderPage()),
                )
              else
                PromoBanner(
                  title: 'Pedidos Disponíveis',
                  subtitle: 'Veja os serviços que você pode atender',
                  onTap: () => Get.to(() => const OpenOrdersPage()),
                ),
              const SizedBox(height: 28),

            /// Categorias
            const CategoriesSection(),
            const SizedBox(height: 28),

            /// Histórico
            const HistorySection(),

            /// Respiro para não colar/ficar atrás da NavBar
            SizedBox(height: kBottomNavigationBarHeight + bottomInset + 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: ConsColors.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.account_circle, size: 64, color: ConsColors.blackText),
                const SizedBox(height: 8),
                Obx(() {
                  final homeController = Get.find<HomeController>();
                  return Text(
                    homeController.welcomeMessage.value,
                    style: const TextStyle(
                      color: ConsColors.blackText,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Início'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.search),
            title: const Text('Buscar Serviços'),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => const SearchScreen());
            },
          ),
          ListTile(
            leading: const Icon(Icons.work),
            title: const Text('Trabalhe Conosco'),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => const BecomeProviderPage());
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configurações'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
