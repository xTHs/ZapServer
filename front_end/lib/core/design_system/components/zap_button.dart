import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';
import '../tokens/app_spacing.dart';

enum ZapButtonType { primary, secondary, outline, text }

enum ZapButtonSize { small, medium, large }

class ZapButton extends StatelessWidget {
  const ZapButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = ZapButtonType.primary,
    this.size = ZapButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final ZapButtonType type;
  final ZapButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final height = size == ZapButtonSize.small
        ? 40.0
        : size == ZapButtonSize.large
        ? 56.0
        : 48.0;

    final textStyle = size == ZapButtonSize.small ? ZapTypography.buttonSmall : ZapTypography.button;

    Widget child = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                type == ZapButtonType.primary ? ZapColors.black : ZapColors.yellow,
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: ZapSpacing.s)],
              Text(text),
            ],
          );

    switch (type) {
      case ZapButtonType.primary:
        return SizedBox(
          height: height,
          width: fullWidth ? double.infinity : null,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(textStyle: textStyle),
            child: child,
          ),
        );

      case ZapButtonType.secondary:
        return SizedBox(
          height: height,
          width: fullWidth ? double.infinity : null,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? ZapColors.darkSurfaceElevated : ZapColors.lightSurfaceElevated,
              foregroundColor: isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary,
              textStyle: textStyle,
            ),
            child: child,
          ),
        );

      case ZapButtonType.outline:
        return SizedBox(
          height: height,
          width: fullWidth ? double.infinity : null,
          child: OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: OutlinedButton.styleFrom(textStyle: textStyle),
            child: child,
          ),
        );

      case ZapButtonType.text:
        return TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(foregroundColor: ZapColors.yellow, textStyle: textStyle),
          child: child,
        );
    }
  }
}
