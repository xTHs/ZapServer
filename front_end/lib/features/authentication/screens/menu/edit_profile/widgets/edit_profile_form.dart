import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../../../../common/widgets/form_fields/custom_text_field.dart';
import '../../../../../../common/widgets/buttons/custom_button.dart';
import 'profile_photo_widget.dart';
import '../../../../controllers/auth_controller.dart';

class EditProfileForm extends StatefulWidget {
  const EditProfileForm({super.key});

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    final user = authController.user.value;
    if (user != null) {
      _nameController.text = user.nome;
      _emailController.text = user.email;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const ProfilePhotoWidget(),
            const SizedBox(height: 32),

            Obx(() {
              final user = authController.user.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(
                    controller: _nameController,
                    labelText: TTexts.name,
                    prefixIcon: const Icon(Icons.person_outline),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return TTexts.nameIsRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ConsColors.lightGray.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ConsColors.lightGray),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.email_outlined, color: ConsColors.gray),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Email',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: ConsColors.gray,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user?.email ?? 'Não informado',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: ConsColors.blackText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.lock_outline, size: 20, color: ConsColors.gray),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ConsColors.lightGray.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ConsColors.lightGray),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.badge_outlined, color: ConsColors.gray),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tipo de Conta',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: ConsColors.gray,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user?.tipo == 'cliente' ? 'Cliente' : 'Prestador',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: ConsColors.blackText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.lock_outline, size: 20, color: ConsColors.gray),
                      ],
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 32),

            Obx(() => CustomButton(
              text: TTexts.saveChanges,
              isLoading: authController.isLoading,
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  await authController.updateProfile(_nameController.text.trim());
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                }
              },
            )),
          ],
        ),
      ),
    );
  }
}