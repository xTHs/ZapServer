import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';

class BaseTile extends StatelessWidget {
  const BaseTile({
    super.key,
    required this.icon,
    required this.title,
    this.height = 86,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ConsColors.lightGray,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(icon, size: 32, color: ConsColors.iconGrey),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: ConsColors.blackText,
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