import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ConnectionTest {
  static Future<bool> testConnection() async {
    try {
      final urls = [
        'http://10.0.2.2:3000/api',
        'http://localhost:3000/api',
        'http://127.0.0.1:3000/api',
      ];

      for (String url in urls) {
        try {
          final response = await http.get(
            Uri.parse('$url/health'),
            headers: {'Content-Type': 'application/json'},
          ).timeout(const Duration(seconds: 5));
          
          if (response.statusCode == 200 || response.statusCode == 404) {
            if (kDebugMode) debugPrint('✅ Conexão OK com: $url');
            return true;
          }
        } catch (e) {
          if (kDebugMode) debugPrint('❌ Falha em: $url - $e');
          continue;
        }
      }
      
      return false;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Erro geral de conexão: $e');
      return false;
    }
  }
}