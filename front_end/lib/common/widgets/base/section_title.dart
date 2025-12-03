import 'package:flutter/material.dart';
import '../../../utils/theme/app_colors.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.fontSize = 20,
    this.color,
  });

  final String title;
  final double fontSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = color ?? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);

    return Text(
      title,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
    );
  }
}
