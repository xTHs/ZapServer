import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:front_end/utils/constants/categories.dart';
import 'package:get/get.dart';
import 'category_tile.dart';
import '../../make_services/make_service_page.dart';
import '../../open_orders/open_orders_page.dart';
import '../../../controllers/auth_controller.dart';
import '../../../../../common/widgets/base/section_title.dart';

class AllCategoriesSection extends StatelessWidget {
  const AllCategoriesSection({super.key});

  static final List<String> _allCategories = AppCategories.all;
  static const List<IconData> _categoryIcons = AppCategories.icons;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: TTexts.allCategories),
        const SizedBox(height: 14),
        ...List.generate(
          _allCategories.length,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CategoryTile(
              icon: _categoryIcons[i],
              title: _allCategories[i],
              onTap: () {
                final authController = Get.find<AuthController>();
                final userType = authController.user.value?.tipo;
                
                if (userType == 'prestador') {
                  Get.to(() => OpenOrdersPage(selectedCategory: _allCategories[i]));
                } else {
                  Get.to(() => MakeServicePage(preselectedCategory: _allCategories[i]));
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}