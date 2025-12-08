import 'package:front_end/utils/constants/text_strings.dart';
import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';

class ProfilePhotoWidget extends StatefulWidget {
  const ProfilePhotoWidget({super.key});

  @override
  State<ProfilePhotoWidget> createState() => _ProfilePhotoWidgetState();
}

class _ProfilePhotoWidgetState extends State<ProfilePhotoWidget> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              const CircleAvatar(
                radius: 56,
                backgroundColor: ConsColors.profileAvatarBg,
                child: Icon(
                  Icons.person,
                  size: 56,
                  color: ConsColors.blackText,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: ConsColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.camera_alt, size: 20),
                    color: ConsColors.blackText,
                    onPressed: () {
                      // TODO: Implementar seleção de foto
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () {
              // TODO: Implementar seleção de foto
            },
            icon: const Icon(Icons.edit, size: 16),
            label: const Text(TTexts.editPhoto),
            style: TextButton.styleFrom(
              foregroundColor: ConsColors.gray,
            ),
          ),
        ],
      ),
    );
  }
}