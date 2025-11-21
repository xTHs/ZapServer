import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../../common/widgets/base/section_title.dart';

class CategoryDetailPage extends StatelessWidget {
  final String categoryName;

  const CategoryDetailPage({
    super.key,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
        backgroundColor: ConsColors.primary,
        foregroundColor: ConsColors.blackText,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.build,
              size: 80,
              color: ConsColors.primary,
            ),
            const SizedBox(height: 20),
            SectionTitle(
              title: '${TTexts.servicesOf} $categoryName',
              fontSize: 24,
            ),
            const SizedBox(height: 10),
            Text(
              TTexts.findBestProfessionals,
              style: TextStyle(
                fontSize: 16,
                color: ConsColors.gray
              ),
            ),
          ],
        ),
      ),
    );
  }
}