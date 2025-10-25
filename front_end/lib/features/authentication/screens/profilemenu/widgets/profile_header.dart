import 'package:flutter/material.dart';
import 'profile_info.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).viewPadding.top;
    
    return Container(
      padding: EdgeInsets.fromLTRB(0, topPadding + 12, 0, 0),
      child: const ProfileInfo(),
    );
  }
}