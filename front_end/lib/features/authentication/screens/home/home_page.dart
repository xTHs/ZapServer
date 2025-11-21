import 'package:front_end/common/widgets/search_bar/custom_search_bar.dart';
import 'widgets/promo_banner.dart';
import 'widgets/categories_section.dart';
import 'widgets/history_section.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;

    return Scaffold(
      backgroundColor: ConsColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          children: [
            /// Search / top bar
            CustomSearchBar(
              hintText: TTexts.search,
              onMenuTap: () {},
              onChanged: (value) {},
              onSubmitted: (value) {},
            ),
            const SizedBox(height: 20),

            /// Banner
            PromoBanner(
              title: TTexts.workWithUsTitle,
              subtitle: TTexts.workWithUsSubtitle,
              onTap: () {},
            ),
            const SizedBox(height: 28),

            /// Categorias
            const CategoriesSection(),
            const SizedBox(height: 28),

            /// Histórico
            const HistorySection(),

            /// Respiro para não colar/ficar atrás da NavBar
            SizedBox(height: kBottomNavigationBarHeight + bottomInset + 12),
          ],
        ),
      ),
    );
  }
}
