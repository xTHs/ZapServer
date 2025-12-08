import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

class ZapCard extends StatelessWidget {
  const ZapCard({super.key, required this.child, this.padding, this.margin, this.onTap, this.elevation});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double? elevation;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: isDark ? ZapColors.darkSurface : ZapColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: ZapColors.darkBorder) : null,
        boxShadow: !isDark && (elevation ?? 2) > 0
            ? [
                BoxShadow(
                  color: ZapColors.black.withOpacity(0.05),
                  blurRadius: elevation ?? 10,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Padding(padding: padding ?? const EdgeInsets.all(ZapSpacing.m), child: child),
    );

    if (onTap != null) {
      return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: card);
    }

    return card;
  }
}
