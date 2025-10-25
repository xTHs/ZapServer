import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          TTexts.termsAndConditions,
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: ConsColors.blackText),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1. Aceitação dos Termos',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: ConsColors.blackText,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Ao utilizar o ZapServ, você concorda com estes termos e condições.',
                style: TextStyle(
                  fontSize: 14,
                  color: ConsColors.textGrey,
                ),
              ),
              SizedBox(height: 16),
              
              Text(
                '2. Uso do Serviço',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: ConsColors.blackText,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'O ZapServ é uma plataforma para conectar prestadores de serviços com clientes.',
                style: TextStyle(
                  fontSize: 14,
                  color: ConsColors.textGrey,
                ),
              ),
              SizedBox(height: 16),
              
              Text(
                '3. Responsabilidades',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: ConsColors.blackText,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Os usuários são responsáveis por suas ações e pelo conteúdo que publicam.',
                style: TextStyle(
                  fontSize: 14,
                  color: ConsColors.textGrey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}