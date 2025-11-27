class ApiConstants {
  // Configuração de ambiente
  // MUDE AQUI: 'emulator' para emulador Android, 'simulator' para iOS, 'device' para físico
  static const String environment = 'device'; // 'emulator', 'simulator', 'device'
  
  // Para dispositivo físico, coloque o IP da sua máquina aqui
  static const String deviceIp = '192.168.1.196';
  
  static String get baseUrl {
    switch (environment) {
      case 'emulator':
        return 'http://10.0.2.2:18847/api/v1';
      case 'simulator':
        return 'http://localhost:18847/api/v1';
      case 'device':
        return 'http://$deviceIp:18847/api/v1';
      default:
        return 'http://localhost:18847/api/v1';
    }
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