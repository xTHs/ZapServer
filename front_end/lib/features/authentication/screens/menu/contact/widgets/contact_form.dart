import 'package:flutter/material.dart';
import 'package:front_end/common/widgets/buttons/custom_button.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';

class ContactForm extends StatefulWidget {
  const ContactForm({super.key});

  @override
  State<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<ContactForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: TTexts.name,
              filled: true,
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? TTexts.nameIsRequired : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: TTexts.email,
              filled: true,
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return TTexts.emailIsRequired;
              final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v.trim());
              return ok ? null : TTexts.invalidEmail;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _msgCtrl,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: TTexts.message,
              alignLabelWithHint: true,
              filled: true,
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? TTexts.tapToWriteMessage : null,
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: TTexts.saveChanges,
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(TTexts.phoneUpdatedSuccessfully),
                    backgroundColor: ConsColors.primary,
                  ),
                );
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }
}
