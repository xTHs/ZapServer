import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConstants {
  // Porta da API
  static const int _apiPort = 8847;

  // Base URL da API (muda conforme a plataforma)
  static String get baseUrl {
    if (kIsWeb) {
      // Quando roda no navegador (Flutter Web no Chrome do PC)
      return 'http://localhost:$_apiPort/api/v1';
    }

    // Quando roda no emulador Android (10.0.2.2 = host/PC)
    return 'http://10.0.2.2:$_apiPort/api/v1';
  }

  // Endpoints de autenticação
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String refreshEndpoint = '/auth/refresh';
  static const String logoutEndpoint = '/auth/logout';
  static const String meEndpoint = '/auth/me';
  
  // Endpoints de usuário
  static const String userProfileEndpoint = '/users/profile';
  
  // Endpoints de serviços
  static const String servicesEndpoint = '/services';
  
  // Endpoints de mensagens
  static const String messagesEndpoint = '/messages';
  
  // Endpoints de pagamentos
  static const String paymentsEndpoint = '/payments';
  static const String paymentMethodsEndpoint = '/payment-methods';
  
  // Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user';
}
