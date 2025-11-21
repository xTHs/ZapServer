import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../../../core/widgets/base_widget.dart';

class CustomTextField extends BaseWidget {
  const CustomTextField({
    super.key,
    required this.labelText,
    this.prefixIcon,
    this.controller,
    this.keyboardType,
    this.validator,
    this.obscureText = false,
    this.suffixIcon,
    this.onChanged,
  });

  final String labelText;
  final Widget? prefixIcon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool obscureText;
  final Widget? suffixIcon;
  final void Function(String)? onChanged;

  @override
  Widget buildContent(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      onChanged: onChanged,
      style: const TextStyle(color: ConsColors.lightGray),
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
      ),
      validator: validator,
    );
  }
}