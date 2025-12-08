import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'widgets/make_service_form.dart';

class MakeServicePage extends StatelessWidget {
  const MakeServicePage({super.key, this.preselectedCategory});

  final String? preselectedCategory;

  @override
  Widget build(BuildContext context) {
    final serviceToEdit = Get.arguments;
    final isEditing = serviceToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Editar Pedido' : TTexts.createService,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: MakeServiceForm(preselectedCategory: preselectedCategory, serviceToEdit: serviceToEdit),
      ),
    );
  }
}
