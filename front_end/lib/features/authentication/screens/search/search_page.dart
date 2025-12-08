import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/design_system/design_system.dart';
import 'package:front_end/common/widgets/search_bar/custom_search_bar.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:front_end/features/services/controllers/service_controller.dart';
import 'widgets/recommended_section.dart';
import 'widgets/all_categories_section.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final serviceController = Get.find<ServiceController>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(ZapSpacing.l, 12, ZapSpacing.l, ZapSpacing.l),
          children: [
            CustomSearchBar(
              hintText: TTexts.searchServices,
              onMenuTap: () {},
              onChanged: (value) {},
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  serviceController.searchServices();
                }
              },
            ),
            const SizedBox(height: ZapSpacing.l),

            const RecommendedSection(),
            const SizedBox(height: ZapSpacing.l),

            const AllCategoriesSection(),

            SizedBox(height: kBottomNavigationBarHeight + bottomInset + 12),
          ],
        ),
      ),
    );
  }
}
