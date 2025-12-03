import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/theme/app_colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'history_tile.dart';
import '../../../../home/controllers/home_controller.dart';

class HistorySection extends StatelessWidget {
  const HistorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Obx(() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          TTexts.history,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        homeController.userHistory.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Você ainda não possui histórico de serviços',
                    style: TextStyle(color: textSecondary),
                  ),
                ),
              )
            : Column(
                children: homeController.userHistory.take(3).map((service) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HistoryTile(
                      title: service.titulo,
                      description: service.descricao,
                      onTap: () {},
                    ),
                  );
                }).toList(),
              ),
      ],
    ));
  }
}
