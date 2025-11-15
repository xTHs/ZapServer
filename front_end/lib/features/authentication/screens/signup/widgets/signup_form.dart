import 'package:front_end/utils/constants/colors.dart';
import 'package:front_end/utils/constants/sizes.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../controllers/auth_controller.dart';
import 'package:front_end/utils/validators/form_validators.dart';
import '../../../../../utils/helpers/location_helper.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _cpfController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthController _authController = Get.find<AuthController>();

  String? _genero;
  double? _latitude;
  double? _longitude;
  bool _locationEnabled = false;

  bool _acceptTerms = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _cpfController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (!_acceptTerms) {
        Get.snackbar(
          TTexts.error,
          TTexts.mustAcceptTerms,
          backgroundColor: ConsColors.red,
          colorText: ConsColors.white,
        );
        return;
      }

      if (_genero == null) {
        Get.snackbar(
          TTexts.error,
          TTexts.selectGender,
          backgroundColor: ConsColors.red,
          colorText: ConsColors.white,
        );
        return;
      }

      // Capturar localização se habilitada mas ainda não capturada
      if (_locationEnabled && (_latitude == null || _longitude == null)) {
        final locationData = await LocationHelper.getLocationData();
        if (locationData != null) {
          _latitude = locationData['latitude'];
          _longitude = locationData['longitude'];
        }
      }

      _authController.register(
        nome: _nameController.text.trim(),
        email: _emailController.text.trim(),
        telefone: _phoneController.text.trim(),
        senha: _passwordController.text,
        tipo: 'cliente',
        latitude: _latitude,
        longitude: _longitude,
        raioKm: 10,
      );
    }
  }

  void _toggleLocation() async {
    if (!_locationEnabled) {
      final locationData = await LocationHelper.getLocationData();
      if (locationData != null) {
        setState(() {
          _latitude = locationData['latitude'];
          _longitude = locationData['longitude'];
          _locationEnabled = true;
        });
        Get.snackbar(
          'Localização Capturada',
          'Sua localização foi salva com sucesso!',
          backgroundColor: ConsColors.success,
          colorText: ConsColors.white,
        );
      }
    } else {
      setState(() {
        _latitude = null;
        _longitude = null;
        _locationEnabled = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          /// 1) Name
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: TTexts.name,
              prefixIcon: Icon(Iconsax.user),
            ),
            validator: (value) => TValidator.validateEmptyText(TTexts.name, value),
          ),
          const SizedBox(height: TSizes.spaceBtwInputFields),

          /// 2) Email
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: TTexts.email,
              prefixIcon: Icon(Iconsax.direct),
            ),
            validator: TValidator.validateEmail,
          ),
          const SizedBox(height: TSizes.spaceBtwInputFields),

          /// 3) CPF (não usado na API, mas mantido para compatibilidade)
          TextFormField(
            controller: _cpfController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: TTexts.cpf,
              prefixIcon: Icon(Iconsax.card),
            ),
            validator: (value) => TValidator.validateEmptyText(TTexts.cpf, value),
          ),
          const SizedBox(height: TSizes.spaceBtwInputFields),

          /// 4) Gender 
          DropdownButtonFormField<String>(
            value: _genero,
            items: [
              DropdownMenuItem(value: 'Masculino', child: Text(TTexts.genderMale)),
              DropdownMenuItem(value: 'Feminino', child: Text(TTexts.genderFemale)),
            ],
            onChanged: (val) => setState(() => _genero = val),
            decoration: const InputDecoration(
              labelText: TTexts.gender,
              prefixIcon: Icon(Iconsax.user_tag),
            ),
            icon: const Icon(Iconsax.arrow_down_1),
          ),

          const SizedBox(height: TSizes.spaceBtwInputFields),

          /// 5) Phone Number
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: TTexts.phoneNumber,
              prefixIcon: Icon(Iconsax.call),
            ),
            validator: TValidator.validatePhoneNumber,
          ),
          const SizedBox(height: TSizes.spaceBtwInputFields),

          /// 6) Password
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: TTexts.password,
              prefixIcon: const Icon(Iconsax.password_check),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Iconsax.eye_slash : Iconsax.eye),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: TValidator.validatePassword,
          ),
          const SizedBox(height: TSizes.spaceBtwInputFields),

          /// 7) Location Toggle
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: ConsColors.greyShade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _locationEnabled ? Iconsax.location : Iconsax.location_slash,
                  color: _locationEnabled ? ConsColors.success : ConsColors.gray,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Compartilhar Localização',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        _locationEnabled 
                            ? 'Localização capturada ✓' 
                            : 'Opcional - para encontrar serviços próximos',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _locationEnabled ? ConsColors.success : ConsColors.greyShade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _locationEnabled,
                  onChanged: (value) => _toggleLocation(),
                ),
              ],
            ),
          ),
          const SizedBox(height: TSizes.spaceBtwInputFields),

          // Terms & Conditions Checkbox
          Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _acceptTerms,
                  onChanged: (value) => setState(() => _acceptTerms = value ?? false),
                ),
              ),
              const SizedBox(width: TSizes.spaceBtwItems),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${TTexts.iAgreeTo} ',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      TextSpan(
                        text: TTexts.privacyPolicy,
                        style: Theme.of(context).textTheme.bodyMedium!.apply(
                              color: ConsColors.blackText,
                              decoration: TextDecoration.underline,
                              decorationColor: ConsColors.blackText,
                            ),
                      ),
                      TextSpan(
                        text: ' ${TTexts.and} ',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      TextSpan(
                        text: TTexts.termsOfUse,
                        style: Theme.of(context).textTheme.bodyMedium!.apply(
                              color: ConsColors.blackText,
                              decoration: TextDecoration.underline,
                              decorationColor: ConsColors.blackText,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: TSizes.spaceBtwSections),

          /// Sign Up Button
          Obx(() => SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _authController.isLoading.value ? null : _submit,
              child: _authController.isLoading.value
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(ConsColors.primary),
                      ),
                    )
                  : const Text(
                      TTexts.createAccount,
                      style: TextStyle(
                        color: ConsColors.primary,
                      ),
                    ),
            ),
          )),
        ],
      ),
    );
  }
}
