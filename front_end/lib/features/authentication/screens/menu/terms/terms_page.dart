import 'package:flutter/material.dart';
import '../../../../../core/design_system/design_system.dart';
import 'package:front_end/utils/constants/text_strings.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary;
    final textSecondary = isDark ? ZapColors.darkTextSecondary : ZapColors.lightTextSecondary;

    return Scaffold(
      appBar: ZapAppBar(title: TTexts.termsAndConditions),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(ZapSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('1. Aceitação dos Termos',
                  style: ZapTypography.headingSmall.copyWith(color: textPrimary)),
              SizedBox(height: ZapSpacing.s),
              Text('Ao utilizar o ZapServ, você concorda com estes termos e condições.',
                  style: ZapTypography.bodyMedium.copyWith(color: textSecondary)),
              SizedBox(height: ZapSpacing.m),
              Text('2. Uso do Serviço', style: ZapTypography.headingSmall.copyWith(color: textPrimary)),
              SizedBox(height: ZapSpacing.s),
              Text('O ZapServ é uma plataforma para conectar prestadores de serviços com clientes.',
                  style: ZapTypography.bodyMedium.copyWith(color: textSecondary)),
              SizedBox(height: ZapSpacing.m),
              Text('3. Responsabilidades', style: ZapTypography.headingSmall.copyWith(color: textPrimary)),
              SizedBox(height: ZapSpacing.s),
              Text('Os usuários são responsáveis por suas ações e pelo conteúdo que publicam.',
                  style: ZapTypography.bodyMedium.copyWith(color: textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
