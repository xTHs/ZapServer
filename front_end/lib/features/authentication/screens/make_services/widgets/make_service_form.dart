import 'package:flutter/material.dart';
import 'package:front_end/utils/helpers/app_logger_helper.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import '../../../../../common/widgets/form_fields/custom_text_field.dart';
import '../../../../../common/widgets/buttons/custom_button.dart';
import '../../../../services/controllers/service_controller.dart';
import '../../../../home/controllers/home_controller.dart';
import '../../../../../utils/helpers/location_helper.dart';
import '../../navigation/navigation_menu.dart';
import 'photo_picker_widget.dart';

class MakeServiceForm extends StatefulWidget {
  const MakeServiceForm({super.key, this.preselectedCategory, this.serviceToEdit});

  final String? preselectedCategory;
  final Map<String, dynamic>? serviceToEdit;

  @override
  State<MakeServiceForm> createState() => _MakeServiceFormState();
}

class _MakeServiceFormState extends State<MakeServiceForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _priceController = TextEditingController();
  int? _selectedCategoryId;
  String? _selectedCategoryName;
  double? _latitude;
  double? _longitude;
  bool _locationEnabled = false;
  final homeController = Get.find<HomeController>();

  @override
  void initState() {
    super.initState();
    // Garantir que ServiceController esteja inicializado
    try {
      Get.find<ServiceController>();
    } catch (e) {
      // Controller não encontrado, não faz nada
    }
    
    // Carregar categorias se estiver vazio
    if (homeController.categories.isEmpty) {
      homeController.loadCategories();
    }
    
    // Se está editando, preencher os campos
    if (widget.serviceToEdit != null) {
      final service = widget.serviceToEdit!;
      _titleController.text = service['titulo'] ?? '';
      _descriptionController.text = service['descricao'] ?? '';
      _addressController.text = service['endereco_texto'] ?? '';
      _priceController.text = service['preco_estimado']?.toString() ?? '';
      _selectedCategoryId = service['categoria_id'];
      _latitude = service['latitude']?.toDouble();
      _longitude = service['longitude']?.toDouble();
      _locationEnabled = _latitude != null && _longitude != null;
    } else if (widget.preselectedCategory != null) {
      _selectedCategoryName = widget.preselectedCategory;
      // Encontrar o ID da categoria correspondente
      final category = homeController.categories.firstWhereOrNull(
        (cat) => cat.nome == widget.preselectedCategory,
      );
      _selectedCategoryId = category?.id;
    }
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
            style: const TextStyle(color: ConsColors.blackText),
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

          Obx(() => DropdownButtonFormField<int>(
            value: _selectedCategoryId,
            decoration: const InputDecoration(
              labelText: TTexts.category,
            ),
            items: homeController.categories.map((category) {
              return DropdownMenuItem<int>(
                value: category.id,
                child: Text(category.nome),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCategoryId = value;
              });
            },
            validator: (value) {
              if (value == null) {
                return TTexts.categoryRequired;
              }
              return null;
            },
          )),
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

          Obx(() {
            final controller = Get.find<ServiceController>();
            return CustomButton(
              text: widget.serviceToEdit != null ? 'Atualizar Serviço' : TTexts.publishService,
              onPressed: controller.isCreating.value ? null : () async {
                if (_formKey.currentState!.validate()) {
                  double? precoEstimado;
                  if (_priceController.text.isNotEmpty) {
                    precoEstimado = double.tryParse(_priceController.text.replaceAll(',', '.'));
                  }
                  
                  if (widget.serviceToEdit != null) {
                    // Editar serviço existente
                    final serviceData = {
                      'titulo': _titleController.text.trim(),
                      'descricao': _descriptionController.text.trim(),
                      'categoria_id': _selectedCategoryId!,
                      'endereco_texto': _addressController.text.trim(),
                      'latitude': _latitude,
                      'longitude': _longitude,
                      'preco_estimado': precoEstimado,
                    };
                    await controller.updateService(widget.serviceToEdit!['id'], serviceData);
                    Get.offAllNamed('/navigation');
                    Future.delayed(const Duration(milliseconds: 100), () {
                      try {
                        final navController = Get.find<NavigationController>();
                        navController.selectedIndex.value = 2;
                      } catch (e) {
                        AppLogger.e('Erro ao mudar aba: $e');
                      }
                    });
                  } else {
                    // Criar novo serviço
                    await controller.createService(
                      titulo: _titleController.text.trim(),
                      descricao: _descriptionController.text.trim(),
                      categoriaId: _selectedCategoryId!,
                      enderecoTexto: _addressController.text.trim(),
                      latitude: _latitude,
                      longitude: _longitude,
                      precoEstimado: precoEstimado,
                    );
                  }
                }
              },
            );
          }),
        ],
      ),
    );
  }
}