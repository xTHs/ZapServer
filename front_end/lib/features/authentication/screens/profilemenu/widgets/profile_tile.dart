import 'package:flutter/material.dart';
import '../../../../../core/design_system/design_system.dart';

class ProfileTile extends StatelessWidget {
  const ProfileTile({super.key, required this.icon, required this.title, this.textColor, this.onTap});

  final IconData icon;
  final String title;
  final Color? textColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary;
    final textTertiary = isDark ? ZapColors.darkTextTertiary : ZapColors.lightTextTertiary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ZapSpacing.m, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: textColor ?? textPrimary),
            const SizedBox(width: ZapSpacing.m),
            Expanded(
              child: Text(
                title,
                style: ZapTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500, color: textColor ?? textPrimary),
              ),
            ),
            Icon(Icons.chevron_right, size: 20, color: textTertiary),
          ],
        ),
      ),
    );
  }
}
