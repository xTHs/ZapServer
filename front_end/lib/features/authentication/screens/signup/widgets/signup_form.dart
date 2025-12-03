import 'package:front_end/utils/theme/app_colors.dart';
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
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthController _authController = Get.find<AuthController>();
  double? _latitude;
  double? _longitude;
  bool _locationEnabled = false;

  bool _acceptTerms = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (!_acceptTerms) {
        Get.snackbar(
          'Erro',
          'Você precisa aceitar os termos',
          backgroundColor: AppColors.error,
          colorText: AppColors.white,
        );
        return;
      }

      if (_locationEnabled && (_latitude == null || _longitude == null)) {
        final locationData = await LocationHelper.getLocationData();
        if (locationData != null) {
          _latitude = locationData['latitude'];
          _longitude = locationData['longitude'];
        }
      }

      final telefone = _phoneController.text.trim().replaceAll(RegExp(r'[^0-9+]'), '');

      _authController.register(
        nome: _nameController.text.trim(),
        email: _emailController.text.trim(),
        telefone: telefone,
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
          backgroundColor: AppColors.success,
          colorText: AppColors.white,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _nameController,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              labelText: TTexts.name,
              labelStyle: TextStyle(color: textSecondary),
              prefixIcon: Icon(Iconsax.user, color: textSecondary),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: border),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: primary, width: 2),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
            ),
            validator: (value) => TValidator.validateEmptyText(TTexts.name, value),
          ),
          const SizedBox(height: TSizes.spaceBtwInputFields),

          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              labelText: TTexts.email,
              labelStyle: TextStyle(color: textSecondary),
              prefixIcon: Icon(Iconsax.direct, color: textSecondary),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: border),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: primary, width: 2),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
            ),
            validator: TValidator.validateEmail,
          ),
          const SizedBox(height: TSizes.spaceBtwInputFields),

          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              labelText: TTexts.phoneNumber,
              labelStyle: TextStyle(color: textSecondary),
              prefixIcon: Icon(Iconsax.call, color: textSecondary),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: border),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: primary, width: 2),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
            ),
            validator: TValidator.validatePhoneNumber,
          ),
          const SizedBox(height: TSizes.spaceBtwInputFields),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              labelText: TTexts.password,
              labelStyle: TextStyle(color: textSecondary),
              prefixIcon: Icon(Iconsax.password_check, color: textSecondary),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: border),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: primary, width: 2),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Iconsax.eye_slash : Iconsax.eye, color: textSecondary),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: TValidator.validatePassword,
          ),
          const SizedBox(height: TSizes.spaceBtwInputFields),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  _locationEnabled ? Iconsax.location : Iconsax.location_slash,
                  color: _locationEnabled ? AppColors.success : textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Compartilhar Localização',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: textPrimary,
                        ),
                      ),
                      Text(
                        _locationEnabled 
                            ? 'Localização capturada ✓' 
                            : 'Opcional - para encontrar serviços próximos',
                        style: TextStyle(
                          fontSize: 12,
                          color: _locationEnabled ? AppColors.success : textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _locationEnabled,
                  onChanged: (value) => _toggleLocation(),
                  activeColor: primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: TSizes.spaceBtwInputFields),

          Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _acceptTerms,
                  onChanged: (value) => setState(() => _acceptTerms = value ?? false),
                  fillColor: MaterialStateProperty.resolveWith((states) {
                    if (states.contains(MaterialState.selected)) {
                      return primary;
                    }
                    return border;
                  }),
                ),
              ),
              const SizedBox(width: TSizes.spaceBtwItems),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${TTexts.iAgreeTo} ',
                        style: TextStyle(fontSize: 13, color: textSecondary),
                      ),
                      TextSpan(
                        text: TTexts.privacyPolicy,
                        style: TextStyle(
                          fontSize: 13,
                          color: primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      TextSpan(
                        text: ' ${TTexts.and} ',
                        style: TextStyle(fontSize: 13, color: textSecondary),
                      ),
                      TextSpan(
                        text: TTexts.termsOfUse,
                        style: TextStyle(
                          fontSize: 13,
                          color: primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: TSizes.spaceBtwSections),

          Obx(() => SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _authController.isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: AppColors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _authController.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.black),
                      ),
                    )
                  : const Text(
                      TTexts.createAccount,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
            ),
          )),
        ],
      ),
    );
  }
}
