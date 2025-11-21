import 'package:front_end/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import '../../../../../common/widgets/base/flat_tile.dart';

class ProfileTile extends StatelessWidget {
  const ProfileTile({
    super.key,
    required this.icon,
    required this.title,
    this.textColor,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final Color? textColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return FlatTile(
      icon: icon,
      title: title,
      height: 56,
      textColor: textColor ?? ConsColors.blackText,
      onTap: onTap,
    );
  }
}