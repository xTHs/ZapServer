import 'dart:io';

class EnvConfig {
  // PRODUÇÃO: Configure aqui a URL final
  static const String productionUrl = 'https://api.seudominio.com';
  
  // DESENVOLVIMENTO: Configure o IP da sua máquina local
  static const String localDeviceIp = '192.168.1.197';
  
  static String get apiBaseUrl {
    // Se tiver variável de ambiente (para CI/CD ou builds customizados)
    const envUrl = String.fromEnvironment('API_URL', defaultValue: '');
    if (envUrl.isNotEmpty) return envUrl;
    
    // Detectar ambiente automaticamente
    if (_isProduction) return productionUrl;
    if (_isEmulator) return 'http://10.0.2.2:8847';
    if (_isIOSSimulator) return 'http://localhost:8847';
    
    // Dispositivo físico - usa IP configurado
    return 'http://$localDeviceIp:8847';
  }
  
  static bool get _isProduction => const bool.fromEnvironment('dart.vm.product');
  static bool get _isEmulator => Platform.isAndroid && _isEmulatorDevice;
  static bool get _isIOSSimulator => Platform.isIOS && !_isPhysicalDevice;
  
  static bool get _isEmulatorDevice {
    return Platform.environment.containsKey('ANDROID_EMULATOR_SERIAL');
  }
  
  static bool get _isPhysicalDevice {
    return !Platform.version.contains('simulator');
  }
}
