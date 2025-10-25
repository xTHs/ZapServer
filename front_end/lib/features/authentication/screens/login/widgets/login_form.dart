import 'package:front_end/features/authentication/screens/signup/signup.dart';
import 'package:front_end/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:front_end/utils/constants/sizes.dart';
import 'package:front_end/utils/constants/text_strings.dart';
import 'package:get/get.dart';
import '../../../controllers/auth_controller.dart';
import 'package:front_end/utils/validators/form_validators.dart';


class TLoginForm extends StatefulWidget {
  const TLoginForm({super.key, this.onSubmit, this.onForgotPassword});

  final VoidCallback? onSubmit;
  final VoidCallback? onForgotPassword;

  @override
  State<TLoginForm> createState() => _TLoginFormState();
}

class _TLoginFormState extends State<TLoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final AuthController _authController = Get.find<AuthController>();

  bool _obscure = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      _authController.login(_email.text.trim(), _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: TSizes.spaceBtwSections),
        child: Column(
          children: [
            /// Email
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                // prefixIcon: Icon(Iconsax.direct_right),
                prefixIcon: Icon(Icons.email_outlined),
                labelText: TTexts.email,
              ),
              validator: TValidator.validateEmail,
            ),

            const SizedBox(height: TSizes.spaceBtwInputFields),

            /// Password
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              decoration: InputDecoration(
                // prefixIcon: const Icon(Iconsax.password_check),
                prefixIcon: const Icon(Icons.lock_outline),
                labelText: TTexts.password,
                suffixIcon: IconButton(
                  // icon: Icon(_obscure ? Iconsax.eye_slash : Iconsax.eye),
                  icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (value) => TValidator.validatePassword(value),
            ),

            const SizedBox(height: TSizes.spaceBtwInputFields / 2),

            /// Remember Me & Forget Password
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                /// Remember Me
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (value) =>
                          setState(() => _rememberMe = value ?? false),
                    ),
                    const Text(TTexts.rememberMe),
                  ],
                ),

                /// Forget Password
                TextButton(
                  onPressed: widget.onForgotPassword,
                  child: const Text(TTexts.forgetPassword),
                ),
              ],
            ),

            const SizedBox(height: TSizes.spaceBtwSections),

            /// Botão de Login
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
                        TTexts.signIn,
                        style: TextStyle(color: ConsColors.primary),
                      ),
              ),
            )),

            const SizedBox(height: TSizes.spaceBtwSections),

            /// Create a new account
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.to(() => const SignupScreen()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ConsColors.primary,
                  foregroundColor: ConsColors.blackText,
                  side: const BorderSide(
                    color: ConsColors.blackText,
                    width: 2,
                  ),
                ),
                child: const Text(TTexts.createAccount),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
