import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'history_tile.dart';
import '../../../../home/controllers/home_controller.dart';

class HistorySection extends StatelessWidget {
  const HistorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();

    return Obx(() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          TTexts.history,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: ConsColors.blackText,
          ),
        ),
        const SizedBox(height: 14),
        homeController.featuredServices.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Nenhum serviço em destaque no momento',
                    style: TextStyle(color: ConsColors.textGrey),
                  ),
                ),
              )
            : Column(
                children: homeController.featuredServices.take(3).map((service) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HistoryTile(
                      title: service.titulo,
                      description: service.descricao,
                      onTap: () {
                        // Navegar para detalhes do serviço
                      },
                    ),
                  );
                }).toList(),
              ),
      ],
    ));
  }
}