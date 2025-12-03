import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class ApiTestHelper {
  static Future<bool> testConnection() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConstants.baseUrl.replaceAll('/api/v1', '')}/health'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'] == 'ok';
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> getApiStatus() async {
    try {
      final apiUrl = ApiConstants.baseUrl.replaceAll('/api/v1', '');
      final healthUrl = '$apiUrl/health';
      print('[DEBUG] Testing API at: $healthUrl');
      
      final response = await http
          .get(
            Uri.parse(healthUrl),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return {
          'connected': true,
          'status': 'API Online',
          'data': jsonDecode(response.body),
        };
      } else {
        return {
          'connected': false,
          'status': 'API Error: ${response.statusCode}',
          'data': null,
        };
      }
    } catch (e) {
      final apiUrl = ApiConstants.baseUrl.replaceAll('/api/v1', '');
      return {
        'connected': false,
        'status': 'Conexão falhou com $apiUrl\n\nVerifique:\n1. API está rodando (docker-compose up)\n2. URL correta no arquivo .env\n3. Firewall/rede permite conexão',
        'data': null,
        'error': e.toString(),
      };
    }
  }
}