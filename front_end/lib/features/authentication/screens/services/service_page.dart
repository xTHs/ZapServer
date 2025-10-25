import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'widgets/service_section.dart';
import '../../../../common/widgets/buttons/add_button.dart';
import '../make_services/make_service_page.dart';

class ServicePage extends StatelessWidget {
  const ServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;

    return Scaffold(
      backgroundColor: ConsColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          children: [
            /// Abertos
            const ServiceSection(
              title: TTexts.open,
              itemCount: 3,
            ),
            const SizedBox(height: 28),

            /// Fechados
            const ServiceSection(
              title: TTexts.closed,
              itemCount: 6,
            ),

            /// Respiro para não colar na NavBar
            SizedBox(height: kBottomNavigationBarHeight + bottomInset + 12),
          ],
        ),
      ),
      floatingActionButton: AddButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const MakeServicePage(),
            ),
          );
        },
      ),
    );
  }
}
