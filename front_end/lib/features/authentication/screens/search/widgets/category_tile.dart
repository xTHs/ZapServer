import 'package:flutter/material.dart';
import '../../../../../common/widgets/base_tile.dart';

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return BaseTile(
      icon: icon,
      title: title,
      onTap: onTap,
    );
  }
}