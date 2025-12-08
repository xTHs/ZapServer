import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../../core/design_system/design_system.dart';
import '../../../../payment/controllers/payment_method_controller.dart';

class AddCardPage extends StatefulWidget {
  const AddCardPage({super.key});

  @override
  State<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<AddCardPage> {
  final _formKey = GlobalKey<FormState>();
  final _numberController = TextEditingController();
  final _nameController = TextEditingController();
  final _monthController = TextEditingController();
  final _yearController = TextEditingController();
  final _cvvController = TextEditingController();

  @override
  void dispose() {
    _numberController.dispose();
    _nameController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PaymentMethodController>();

    return Scaffold(
      appBar: const ZapAppBar(title: 'Adicionar Cartão'),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(ZapSpacing.l),
            children: [
              ZapTextField(
                label: 'Número do Cartão',
                hint: '0000 0000 0000 0000',
                controller: _numberController,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.credit_card,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Campo obrigatório';
                  if (value!.replaceAll(' ', '').length < 13) return 'Número inválido';
                  return null;
                },
              ),
              SizedBox(height: ZapSpacing.m),
              ZapTextField(
                label: 'Nome no Cartão',
                hint: 'Nome completo',
                controller: _nameController,
                prefixIcon: Icons.person,
                validator: (value) => value?.isEmpty ?? true ? 'Campo obrigatório' : null,
              ),
              SizedBox(height: ZapSpacing.m),
              Row(
                children: [
                  Expanded(
                    child: ZapTextField(
                      label: 'Mês',
                      hint: 'MM',
                      controller: _monthController,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Obrigatório';
                        final month = int.tryParse(value!);
                        if (month == null || month < 1 || month > 12) return 'Inválido';
                        return null;
                      },
                    ),
                  ),
                  SizedBox(width: ZapSpacing.m),
                  Expanded(
                    child: ZapTextField(
                      label: 'Ano',
                      hint: 'AA',
                      controller: _yearController,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Obrigatório';
                        final year = int.tryParse(value!);
                        if (year == null || year < 24) return 'Inválido';
                        return null;
                      },
                    ),
                  ),
                  SizedBox(width: ZapSpacing.m),
                  Expanded(
                    child: ZapTextField(
                      label: 'CVV',
                      hint: '000',
                      controller: _cvvController,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Obrigatório';
                        if (value!.length < 3) return 'Inválido';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: ZapSpacing.xl),
              Obx(() => ZapButton(
                    text: 'Adicionar Cartão',
                    onPressed: controller.isLoading.value
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              controller.addCreditCard(
                                number: _numberController.text.replaceAll(' ', ''),
                                holderName: _nameController.text,
                                expiryMonth: _monthController.text,
                                expiryYear: _yearController.text,
                                cvv: _cvvController.text,
                              );
                            }
                          },
                    isLoading: controller.isLoading.value,
                    fullWidth: true,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
