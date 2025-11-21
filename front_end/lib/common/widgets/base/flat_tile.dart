import 'package:flutter/material.dart';
import '../../../utils/constants/colors.dart';

class FlatTile extends StatelessWidget {
  const FlatTile({
    super.key,
    required this.icon,
    required this.title,
    this.height = 56,
    this.backgroundColor = ConsColors.white,
    this.textColor = ConsColors.blackText,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final double height;
  final Color backgroundColor;
  final Color textColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(icon, size: 24, color: ConsColors.iconGrey),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}