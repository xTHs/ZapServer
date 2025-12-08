import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';

class ZapLoading extends StatelessWidget {
  const ZapLoading({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(ZapColors.yellow),
          strokeWidth: 3,
        ),
      ),
    );
  }
}
