import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  // PRODUÇÃO: Configure aqui a URL final
  static const String productionUrl = 'https://api.seudominio.com';

  static String get apiBaseUrl {
    // Tentar carregar do .env primeiro
    final envUrl = dotenv.env['API_BASE_URL'];
    if (envUrl != null && envUrl.isNotEmpty) return envUrl;

    // Se tiver variável de ambiente (para CI/CD ou builds customizados)
    const buildEnvUrl = String.fromEnvironment('API_URL', defaultValue: '');
    if (buildEnvUrl.isNotEmpty) return buildEnvUrl;

    // Detectar ambiente automaticamente
    if (_isProduction) return productionUrl;
    if (_isEmulator) return 'http://10.0.2.2:8847';
    if (_isIOSSimulator) return 'http://localhost:8847';

    // Fallback para localhost
    return 'http://localhost:8847';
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
