import 'package:flutter/material.dart';
import 'package:front_end/common/widgets/search_bar/custom_search_bar.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'widgets/recommended_section.dart';
import 'widgets/all_categories_section.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;

    return Scaffold(
      backgroundColor: ConsColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          children: [
            /// Search bar
            CustomSearchBar(
              hintText: TTexts.searchServices,
              onMenuTap: () {},
              onChanged: (value) {},
              onSubmitted: (value) {},
            ),
            const SizedBox(height: 28),

            /// Recomendados
            const RecommendedSection(),
            const SizedBox(height: 28),

            /// Todas as Categorias
            const AllCategoriesSection(),

            /// Respiro para não colar na NavBar
            SizedBox(height: kBottomNavigationBarHeight + bottomInset + 12),
          ],
        ),
      ),
    );
  }
}


