import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:front_end/utils/constants/categories.dart';
import '../../../../../common/widgets/form_fields/custom_text_field.dart';
import '../../../../../common/widgets/buttons/custom_button.dart';
import '../../../../services/controllers/service_controller.dart';
import '../../../../../utils/helpers/location_helper.dart';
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
  final _priceController = TextEditingController();
  String? _selectedCategory;
  double? _latitude;
  double? _longitude;
  bool _locationEnabled = false;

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
    _priceController.dispose();
    super.dispose();
  }

  void _toggleLocation() async {
    if (!_locationEnabled) {
      final locationData = await LocationHelper.getLocationData();
      if (locationData != null) {
        setState(() {
          _latitude = locationData['latitude'];
          _longitude = locationData['longitude'];
          _locationEnabled = true;
        });
        Get.snackbar(
          'Localização Capturada',
          'Localização do serviço salva!',
          backgroundColor: ConsColors.success,
          colorText: ConsColors.white,
        );
      }
    } else {
      setState(() {
        _latitude = null;
        _longitude = null;
        _locationEnabled = false;
      });
    }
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
            controller: _priceController,
            labelText: 'Preço Estimado (R\$)',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: ConsColors.greyShade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _locationEnabled ? Icons.location_on : Icons.location_off,
                  color: _locationEnabled ? ConsColors.success : ConsColors.gray,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Localização do Serviço',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        _locationEnabled 
                            ? 'Localização capturada ✓' 
                            : 'Opcional - para clientes próximos',
                        style: TextStyle(
                          fontSize: 12,
                          color: _locationEnabled ? ConsColors.success : ConsColors.greyShade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _locationEnabled,
                  onChanged: (value) => _toggleLocation(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const PhotoPickerWidget(),
          const SizedBox(height: 32),

          GetBuilder<ServiceController>(
            init: ServiceController(),
            builder: (controller) => CustomButton(
              text: TTexts.publishService,
              onPressed: controller.isCreating.value ? null : () {
                if (_formKey.currentState!.validate()) {
                  final categoryId = AppCategories.getCategoryId(_selectedCategory!);
                  
                  double? precoEstimado;
                  if (_priceController.text.isNotEmpty) {
                    precoEstimado = double.tryParse(_priceController.text.replaceAll(',', '.'));
                  }
                  
                  controller.createService(
                    titulo: _titleController.text.trim(),
                    descricao: _descriptionController.text.trim(),
                    categoriaId: categoryId,
                    enderecoTexto: _addressController.text.trim(),
                    latitude: _latitude,
                    longitude: _longitude,
                    precoEstimado: precoEstimado,
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}