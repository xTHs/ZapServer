import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../../../../common/widgets/form_fields/custom_text_field.dart';
import '../../../../../../common/widgets/form_fields/password_field.dart';
import '../../../../../../common/widgets/form_fields/custom_dropdown.dart';
import '../../../../../../common/widgets/buttons/custom_button.dart';
import 'profile_photo_widget.dart';

class EditProfileForm extends StatefulWidget {
  const EditProfileForm({super.key});

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cpfController = TextEditingController();
  final _dobController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  String? _selectedGender;

  @override
  void dispose() {
    _nameController.dispose();
    _cpfController.dispose();
    _dobController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      _dobController.text = '${date.day}/${date.month}/${date.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const ProfilePhotoWidget(),
          const SizedBox(height: 24),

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

          CustomDropdown<String>(
            labelText: TTexts.gender,
            value: _selectedGender,
            prefixIcon: const Icon(Icons.transgender_outlined),
            items: [
              DropdownMenuItem(value: TTexts.genderMale, child: Text(TTexts.genderMale)),
              DropdownMenuItem(value: TTexts.genderFemale, child: Text(TTexts.genderFemale)),
            ],
            onChanged: (value) {
              setState(() {
                _selectedGender = value;
              });
            },
          ),
          const SizedBox(height: 16),

          CustomTextField(
            controller: _cpfController,
            labelText: TTexts.cpf,
            prefixIcon: const Icon(Icons.assignment_ind_outlined),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return TTexts.cpfIsRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          GestureDetector(
            onTap: _selectDate,
            child: AbsorbPointer(
              child: CustomTextField(
                controller: _dobController,
                labelText: TTexts.dateOfBirth,
                prefixIcon: const Icon(Icons.calendar_today_outlined),
                suffixIcon: IconButton(
                  onPressed: _selectDate,
                  icon: const Icon(Icons.event),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          PasswordField(
            controller: _currentPasswordController,
            labelText: TTexts.password,
          ),
          const SizedBox(height: 16),

          PasswordField(
            controller: _newPasswordController,
            labelText: TTexts.newPassword,
          ),
          const SizedBox(height: 32),

          CustomButton(
            text: TTexts.saveChanges,
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(TTexts.profileUpdatedSuccessfully),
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