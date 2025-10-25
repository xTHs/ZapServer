import 'package:flutter/material.dart';
import 'service_tile.dart';
import '../../../../../common/widgets/base/section_title.dart';

class ServiceSection extends StatelessWidget {
  const ServiceSection({
    super.key,
    required this.title,
    required this.itemCount,
  });

  final String title;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: title),
        const SizedBox(height: 14),
        ...List.generate(
          itemCount,
          (i) => const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: ServiceTile(),
          ),
        ),
      ],
    );
  }
}