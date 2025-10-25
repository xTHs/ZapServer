import 'package:front_end/utils/constants/text_strings.dart';

class TValidator {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return TTexts.emailIsRequired;
    
    // Regex para validação de email
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    
    if (!emailRegExp.hasMatch(value)) return TTexts.invalidEmail;
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return TTexts.passwordIsRequired;
    if (value.length < 6) return TTexts.passwordLengthValidation;
    return null;
  }

  static String? validateEmptyText(String? fieldName, String? value) {
    if (value == null || value.isEmpty) {
      return '$fieldName é obrigatório';
    }
    return null;
  }

  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) return 'Telefone é obrigatório';
    
    // Remove caracteres não numéricos
    final phoneRegExp = RegExp(r'^[\+]?[1-9][\d]{1,14}$');
    
    if (!phoneRegExp.hasMatch(value)) {
      return 'Formato de telefone inválido';
    }
    
    return null;
  }

  static String? validateCPF(String? value) {
    if (value == null || value.isEmpty) return 'CPF é obrigatório';
    
    // Remove caracteres não numéricos
    String cpf = value.replaceAll(RegExp(r'[^0-9]'), '');
    
    if (cpf.length != 11) return 'CPF deve ter 11 dígitos';
    
    // Verifica se todos os dígitos são iguais
    if (RegExp(r'^(\d)\1*$').hasMatch(cpf)) {
      return 'CPF inválido';
    }
    
    return null;
  }
}