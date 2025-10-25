import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:front_end/utils/constants/categories.dart';
import '../../../../../common/widgets/form_fields/custom_text_field.dart';
import '../../../../../common/widgets/buttons/custom_button.dart';
import 'photo_picker_widget.dart';

class MakeServiceForm extends StatefulWidget {
  const MakeServiceForm({super.key, this.preselectedCategory});

  final String? preselectedCategory;

  @override
  State<MakeServiceForm> createState() => _MakeServiceFormState();
}

class _MakeServiceFormState extends State<MakeServiceForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _locationController = TextEditingController();
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.preselectedCategory;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _locationController.dispose();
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
            controller: _titleController,
            labelText: TTexts.titleService,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return TTexts.titleRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _descriptionController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: TTexts.descriptionService,
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return TTexts.descriptionRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            value: _selectedCategory,
            decoration: const InputDecoration(
              labelText: TTexts.category,
            ),
            items: AppCategories.dropdownItems,
            onChanged: (value) {
              setState(() {
                _selectedCategory = value;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return TTexts.categoryRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          CustomTextField(
            controller: _addressController,
            labelText: TTexts.address,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return TTexts.addressRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          CustomTextField(
            controller: _locationController,
            labelText: TTexts.location,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return TTexts.locationRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 24),

          const PhotoPickerWidget(),
          const SizedBox(height: 32),

          CustomButton(
            text: TTexts.publishService,
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                // TODO: Implementar lógica de publicação
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(TTexts.servicePublishedSuccessfully),
                    backgroundColor: ConsColors.green,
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