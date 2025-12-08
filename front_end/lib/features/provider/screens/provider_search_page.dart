import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/design_system/design_system.dart';
import 'package:front_end/common/widgets/search_bar/custom_search_bar.dart';
import '../controllers/provider_search_controller.dart';
import 'widgets/available_orders_section.dart';
import 'widgets/recommended_orders_section.dart';

class ProviderSearchPage extends StatelessWidget {
  const ProviderSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final controller = Get.put(ProviderSearchController(Get.find()));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(ZapSpacing.l, 12, ZapSpacing.l, ZapSpacing.l),
          children: [
            CustomSearchBar(
              hintText: 'Buscar por categoria ou serviço...',
              onMenuTap: () {},
              onChanged: (value) => controller.setSearchQuery(value),
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  controller.searchOrders(value);
                } else {
                  controller.loadAvailableOrders();
                }
              },
            ),
            const SizedBox(height: ZapSpacing.l),
            const RecommendedOrdersSection(),
            const SizedBox(height: ZapSpacing.l),
            const AvailableOrdersSection(),
            SizedBox(height: kBottomNavigationBarHeight + bottomInset + 12),
          ],
        ),
      ),
    );
  }
}
