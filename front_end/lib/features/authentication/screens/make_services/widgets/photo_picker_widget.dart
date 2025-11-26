import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import '../../../../services/controllers/service_controller.dart';

class PhotoPickerWidget extends StatefulWidget {
  const PhotoPickerWidget({super.key});

  @override
  State<PhotoPickerWidget> createState() => _PhotoPickerWidgetState();
}

class _PhotoPickerWidgetState extends State<PhotoPickerWidget> {
  final ImagePicker _picker = ImagePicker();
  final List<File> _selectedImages = [];

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          if (_selectedImages.length < 5) {
            _selectedImages.add(File(image.path));
            // Salvar no controller se existir
            try {
              Get.find<ServiceController>().selectedImages.value = _selectedImages;
            } catch (e) {
              // Controller ainda não inicializado
            }
          } else {
            Get.snackbar(
              'Limite atingido',
              'Máximo de 5 fotos permitidas',
              backgroundColor: ConsColors.error,
              colorText: ConsColors.white,
            );
          }
        });
      }
    } catch (e) {
      Get.snackbar(
        'Erro',
        'Não foi possível selecionar a imagem',
        backgroundColor: ConsColors.error,
        colorText: ConsColors.white,
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
      try {
        Get.find<ServiceController>().selectedImages.value = _selectedImages;
      } catch (e) {
        // Controller ainda não inicializado
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fotos (Opcional - até 5)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: ConsColors.blackText,
          ),
        ),
        const SizedBox(height: 8),
        
        if (_selectedImages.isNotEmpty)
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedImages.length,
              itemBuilder: (context, index) {
                return Stack(
                  children: [
                    Container(
                      width: 100,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: FileImage(_selectedImages[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 12,
                      child: GestureDetector(
                        onTap: () => _removeImage(index),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: ConsColors.error,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 16,
                            color: ConsColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        
        if (_selectedImages.length < 5)
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 120,
              width: double.infinity,
              margin: EdgeInsets.only(top: _selectedImages.isNotEmpty ? 8 : 0),
              decoration: BoxDecoration(
                color: ConsColors.lightGray,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: ConsColors.gray,
                  style: BorderStyle.solid,
                  width: 1,
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo,
                      size: 40,
                      color: ConsColors.gray,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Toque para adicionar foto',
                      style: TextStyle(
                        color: ConsColors.gray,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}