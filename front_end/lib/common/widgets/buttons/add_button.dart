import 'package:flutter/material.dart';
import '../../../utils/constants/colors.dart';

class AddButton extends StatelessWidget {
  const AddButton({
    super.key,
    this.onPressed,
    this.size = 56,
  });

  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      backgroundColor: ConsColors.primary,
      child: const Icon(
        Icons.add,
        color: ConsColors.blackText,
        size: 28,
      ),
    );
  }
}