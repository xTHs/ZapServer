import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/theme/app_colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'category_card.dart';
import '../../make_services/make_service_page.dart';
import '../../open_orders/open_orders_page.dart';
import '../../../controllers/auth_controller.dart';
import '../../../../home/controllers/home_controller.dart';

class CategoriesSection extends StatelessWidget {
  const CategoriesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Obx(() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          TTexts.categories,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        homeController.categories.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Nenhuma categoria disponível'),
                ),
              )
            : SizedBox(
                height: 140,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: homeController.categories.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    final category = homeController.categories[index];
                    return SizedBox(
                      width: 100,
                      child: CategoryCard(
                        label: category.nome,
                        onTap: () {
                          final authController = Get.find<AuthController>();
                          final userType = authController.user.value?.tipo;
                          
                          if (userType == 'prestador') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => OpenOrdersPage(
                                  selectedCategory: category.nome,
                                ),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MakeServicePage(
                                  preselectedCategory: category.nome,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
      ],
    ));
  }
}
