import 'package:flutter/material.dart';
import '../../../utils/constants/colors.dart';
import '../../../core/widgets/base_widget.dart';

class RoundedContainer extends BaseWidget {
  const RoundedContainer({
    super.key,
    required this.child,
    this.color = ConsColors.lightGray,
    this.radius = 12,
    this.padding,
    this.height,
    this.width,
  });

  final Widget child;
  final Color color;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? width;

  @override
  Widget buildContent(BuildContext context) {
    return Container(
      height: height,
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}