import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';

class NotificationTile extends StatefulWidget {
  const NotificationTile({super.key});

  @override
  State<NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<NotificationTile> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: ConsColors.white,
        borderRadius: BorderRadius.circular(0),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_outlined, size: 24, color: ConsColors.iconGrey),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              TTexts.notifications,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: ConsColors.blackText,
              ),
            ),
          ),
          Switch(
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
              });
            },
            activeColor: ConsColors.primary,
          ),
        ],
      ),
    );
  }
}