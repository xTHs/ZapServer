import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:get/get.dart';
import 'category_card.dart';
import '../../make_services/make_service_page.dart';
import '../../../../../common/widgets/base/section_title.dart';

class RecommendedSection extends StatelessWidget {
  const RecommendedSection({super.key});

  static final List<String> _recommendedCategories = [
    TTexts.electrical,
    TTexts.cleaning, 
    TTexts.painting,
    TTexts.plumbing
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: TTexts.recommended),
        const SizedBox(height: 14),
        SizedBox(
          height: 140,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _recommendedCategories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return SizedBox(
                width: 100,
                child: CategoryCard(
                  label: _recommendedCategories[index],
                  onTap: () => Get.to(() => MakeServicePage(preselectedCategory: _recommendedCategories[index])),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}