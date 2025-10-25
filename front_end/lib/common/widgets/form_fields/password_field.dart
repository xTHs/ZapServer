import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:iconsax/iconsax.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.labelText,
    this.controller,
    this.validator,
  });

  final String labelText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscureText,
      style: const TextStyle(color: ConsColors.lightGray),
      decoration: InputDecoration(
        labelText: widget.labelText,
        prefixIcon: const Icon(Iconsax.password_check),
        suffixIcon: IconButton(
          icon: Icon(_obscureText ? Iconsax.eye_slash : Iconsax.eye),
          onPressed: () => setState(() => _obscureText = !_obscureText),
        ),
      ),
      validator: widget.validator,
    );
  }
}