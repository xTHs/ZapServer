import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../../../common/widgets/base_tile.dart';

class ServiceTile extends StatelessWidget {
  const ServiceTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const BaseTile(
      icon: Icons.build,
      title: TTexts.description,
    );
  }
}