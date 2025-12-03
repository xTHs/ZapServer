import 'package:flutter/material.dart';
import '../../../../../utils/constants/colors.dart';


class TFormDivider extends StatelessWidget {
  const TFormDivider({super.key, required this.dividerText});

  final String dividerText;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Divider(
            color: ConsColors.border,
            thickness: 1,
            indent: 60,
            endIndent: 5,
          ),
        ),
        Text(
          dividerText,
          style: const TextStyle(
            fontSize: 13,
            color: ConsColors.textSecondary,
          ),
        ),
        Flexible(
          child: Divider(
            color: ConsColors.border,
            thickness: 1,
            indent: 5,
            endIndent: 60,
          ),
        ),
      ],
    );
  }
}
