import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';

class PhotoPickerWidget extends StatefulWidget {
  const PhotoPickerWidget({super.key});

  @override
  State<PhotoPickerWidget> createState() => _PhotoPickerWidgetState();
}

class _PhotoPickerWidgetState extends State<PhotoPickerWidget> {
  bool _hasPhoto = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Foto (Opcional)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: ConsColors.blackText,
          ),
        ),
        const SizedBox(height: 8),
        
        GestureDetector(
          onTap: () {
            // TODO: Implementar seleção de foto
            setState(() {
              _hasPhoto = !_hasPhoto;
            });
          },
          child: Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: ConsColors.lightGray,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: ConsColors.gray,
                style: BorderStyle.solid,
                width: 1,
              ),
            ),
            child: _hasPhoto
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image,
                          size: 40,
                          color: ConsColors.gray,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Foto selecionada',
                          style: TextStyle(
                            color: ConsColors.gray,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : const Center(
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