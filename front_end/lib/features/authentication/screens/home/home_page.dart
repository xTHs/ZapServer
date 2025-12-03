import 'package:front_end/common/widgets/search_bar/custom_search_bar.dart';
import 'widgets/promo_banner.dart';
import 'widgets/categories_section.dart';
import 'widgets/services_carousel.dart';
import 'widgets/history_section.dart';
import 'package:front_end/utils/theme/app_colors.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: _buildDrawer(context, isDark),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => homeController.loadHomeData(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            children: [
              CustomSearchBar(
                hintText: TTexts.search,
                onMenuTap: () => Scaffold.of(context).openDrawer(),
                onChanged: (value) {},
                onSubmitted: (value) {
                  Get.to(() => const SearchScreen(), arguments: {'query': value});
                },
              ),
              const SizedBox(height: 20),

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

            const CategoriesSection(),
            const SizedBox(height: 28),

            const ServicesCarousel(),
            const SizedBox(height: 28),

            const HistorySection(),

            SizedBox(height: kBottomNavigationBarHeight + bottomInset + 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, bool isDark) {
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightSurface;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurfaceElevated;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return Drawer(
      backgroundColor: bgColor,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: surfaceColor,
              border: Border(bottom: BorderSide(color: borderColor, width: 1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: primary, width: 2),
                  ),
                  child: Icon(Icons.person, size: 32, color: primary),
                ),
                const SizedBox(height: 12),
                Obx(() {
                  final homeController = Get.find<HomeController>();
                  return Text(
                    homeController.welcomeMessage.value,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                }),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.home_outlined, color: textSecondary),
            title: Text('Início', style: TextStyle(color: textPrimary)),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: Icon(Icons.search, color: textSecondary),
            title: Text('Buscar Serviços', style: TextStyle(color: textPrimary)),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => const SearchScreen());
            },
          ),
          ListTile(
            leading: Icon(Icons.work_outline, color: textSecondary),
            title: Text('Trabalhe Conosco', style: TextStyle(color: textPrimary)),
            onTap: () {
              Navigator.pop(context);
              Get.to(() => const BecomeProviderPage());
            },
          ),
          Divider(color: borderColor, height: 1),
          ListTile(
            leading: Icon(Icons.settings_outlined, color: textSecondary),
            title: Text('Configurações', style: TextStyle(color: textPrimary)),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
