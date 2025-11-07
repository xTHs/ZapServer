import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/sizes.dart';
import '../../controllers/auth_controller.dart';

class BecomeProviderPage extends StatelessWidget {
  const BecomeProviderPage({super.key});
  static const String route = '/become-provider';

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: ConsColors.background,
      appBar: AppBar(
        backgroundColor: ConsColors.primary,
        title: const Text(
          'Trabalhe Conosco',
          style: TextStyle(
            color: ConsColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: ConsColors.blackText),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Torne-se um Prestador',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: ConsColors.blackText,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: TSizes.spaceBtwItems),
            
            Text(
              'Você já tem uma conta como cliente. Quer começar a oferecer serviços também?',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: ConsColors.blackText,
              ),
            ),
            const SizedBox(height: TSizes.spaceBtwSections),
            
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Como Prestador você poderá:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: ConsColors.blackText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('• Ver pedidos de serviços abertos'),
                    const Text('• Aceitar trabalhos'),
                    const Text('• Gerenciar sua agenda'),
                    const Text('• Receber pagamentos'),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: TSizes.spaceBtwSections * 2),
            
            Obx(() => SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: authController.isLoading.value 
                    ? null 
                    : () => authController.becomeProvider(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ConsColors.primary,
                  foregroundColor: ConsColors.blackText,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: authController.isLoading.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(ConsColors.blackText),
                        ),
                      )
                    : const Text(
                        'Tornar-me Prestador',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            )),
          ],
        ),
      ),
    );
  }
}