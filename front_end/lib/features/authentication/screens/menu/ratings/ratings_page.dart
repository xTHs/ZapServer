import 'package:flutter/material.dart';
import '../../../../../core/design_system/design_system.dart';

class RatingsPage extends StatelessWidget {
  const RatingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ZapAppBar(title: 'Avaliações'),
      body: ZapEmptyState(
        icon: Icons.star_outline,
        title: 'Nenhuma avaliação ainda',
        subtitle: 'Suas avaliações de serviços aparecerão aqui',
      ),
    );
  }
}
