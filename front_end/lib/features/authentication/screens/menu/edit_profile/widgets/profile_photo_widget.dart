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
    return Column(
      children: [
        const CircleAvatar(
          radius: 48,
          backgroundColor: ConsColors.profileAvatarBg,
          child: Icon(
            Icons.person,
            size: 48,
            color: ConsColors.blackText,
          ),
        ),
        const SizedBox(height: 12),
        
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: const StadiumBorder(),
            side: BorderSide(color: ConsColors.gray),
            foregroundColor: ConsColors.blackText,
          ),
          onPressed: () {
            // TODO: Implementar seleção de foto
          },
          child: const Text(TTexts.editPhoto),
        ),
      ],
    );
  }
}