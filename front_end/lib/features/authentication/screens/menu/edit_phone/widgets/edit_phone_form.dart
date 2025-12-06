import 'package:flutter/material.dart';
import 'package:front_end/features/authentication/controllers/auth_controller.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../../../../../../common/widgets/form_fields/custom_text_field.dart';
import '../../../../../../common/widgets/buttons/custom_button.dart';

class EditPhoneForm extends StatefulWidget {
  const EditPhoneForm({super.key});

  @override
  State<EditPhoneForm> createState() => _EditPhoneFormState();
}

class _EditPhoneFormState extends State<EditPhoneForm> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final AuthController _authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _loadCurrentPhone();
  }

  void _loadCurrentPhone() {
    final currentUser = _authController.user.value;
    if (currentUser?.telefone != null) {
      _phoneController.text = currentUser!.telefone!;
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          CustomTextField(
            controller: _phoneController,
            labelText: TTexts.phoneNumber,
            prefixIcon: const Icon(Icons.phone_outlined),
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return TTexts.phoneIsRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 32),
          
          Obx(() => CustomButton(
            text: TTexts.saveChanges,
            isLoading: _authController.isLoading,
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                await _authController.updatePhone(_phoneController.text.trim());
                Navigator.pop(context);
              }
            },
          )),
        ],
      ),
    );
  }
}