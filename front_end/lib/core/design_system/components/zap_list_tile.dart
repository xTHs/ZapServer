import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';
import '../tokens/app_spacing.dart';

class ZapListTile extends StatelessWidget {
  const ZapListTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.textColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = textColor ?? (isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary);
    final textSecondary = isDark ? ZapColors.darkTextSecondary : ZapColors.lightTextSecondary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ZapSpacing.m, vertical: ZapSpacing.m),
        child: Row(
          children: [
            Icon(icon, color: textSecondary, size: 24),
            const SizedBox(width: ZapSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: ZapTypography.bodyMedium.copyWith(color: textPrimary, fontWeight: FontWeight.w500),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: ZapTypography.bodySmall.copyWith(color: textSecondary)),
                  ],
                ],
              ),
            ),
            trailing ?? Icon(Icons.chevron_right, color: textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}
