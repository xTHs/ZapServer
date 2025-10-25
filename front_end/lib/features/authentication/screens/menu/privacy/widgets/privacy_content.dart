import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';

class PrivacyContent extends StatelessWidget {
  const PrivacyContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            TTexts.dataCollection,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: ConsColors.blackText,
            ),
          ),
          SizedBox(height: 8),
          Text(
            TTexts.dataCollectionText,
            style: TextStyle(
              fontSize: 14,
              color: ConsColors.textGrey,
            ),
          ),
          SizedBox(height: 16),
          
          Text(
            TTexts.dataUsage,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: ConsColors.blackText,
            ),
          ),
          SizedBox(height: 8),
          Text(
            TTexts.dataUsageText,
            style: TextStyle(
              fontSize: 14,
              color: ConsColors.textGrey,
            ),
          ),
          SizedBox(height: 16),
          
          Text(
            TTexts.dataProtection,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: ConsColors.blackText,
            ),
          ),
          SizedBox(height: 8),
          Text(
            TTexts.dataProtectionText,
            style: TextStyle(
              fontSize: 14,
              color: ConsColors.textGrey,
            ),
          ),
        ],
      ),
    );
  }
}