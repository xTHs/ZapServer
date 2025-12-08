import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';
import '../tokens/app_spacing.dart';
import 'zap_button.dart';

class ZapEmptyState extends StatelessWidget {
  const ZapEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionText,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionText;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary = isDark ? ZapColors.darkTextSecondary : ZapColors.lightTextSecondary;
    final textPrimary = isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(ZapSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(color: ZapColors.yellow.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, size: 40, color: ZapColors.yellow),
            ),
            const SizedBox(height: ZapSpacing.l),
            Text(
              title,
              style: ZapTypography.headingMedium.copyWith(color: textPrimary),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: ZapSpacing.s),
              Text(
                subtitle!,
                style: ZapTypography.bodyMedium.copyWith(color: textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: ZapSpacing.l),
              ZapButton(text: actionText!, onPressed: onAction, type: ZapButtonType.outline),
            ],
          ],
        ),
      ),
    );
  }
}
