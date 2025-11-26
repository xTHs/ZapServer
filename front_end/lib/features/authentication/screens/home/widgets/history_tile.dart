import 'package:flutter/material.dart';
import '../../../../../common/widgets/base_tile.dart';

class HistoryTile extends StatelessWidget {
  const HistoryTile({
    super.key,
    this.title = 'Serviço',
    this.description,
    this.onTap,
  });

  final String title;
  final String? description;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return BaseTile(
      icon: Icons.work_outline,
      title: title,
      onTap: onTap,
    );
  }
}