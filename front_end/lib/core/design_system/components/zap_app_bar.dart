import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';

class ZapAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ZapAppBar({super.key, this.title, this.leading, this.actions, this.bottom, this.showBackButton = true});

  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      backgroundColor: isDark ? ZapColors.darkBackground : ZapColors.lightBackground,
      foregroundColor: isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary,
      elevation: 0,
      centerTitle: true,
      leading:
          leading ??
          (showBackButton && Navigator.canPop(context)
              ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context))
              : null),
      title: title != null
          ? Text(
              title!,
              style: ZapTypography.headingMedium.copyWith(
                color: isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary,
              ),
            )
          : null,
      actions: actions,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));
}
