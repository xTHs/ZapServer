import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import 'package:get/get.dart';
import '../../data/services/auth_service.dart';

class HttpInterceptor {
  static final GetStorage _storage = GetStorage();
  static final AuthService _authService = AuthService();

  static Future<http.Response> handleResponse(http.Response response) async {
    // Se o token expirou (401), tentar renovar
    if (response.statusCode == 401) {
      try {
        final refreshToken = _storage.read('refresh_token');
        if (refreshToken != null) {
          // Tentar renovar o token
          await _authService.refreshToken();
          
          // Reenviar a requisição original com o novo token
          // Nota: Isso seria mais complexo em uma implementação real
          // Aqui apenas retornamos a resposta original
          return response;
        }
      } catch (e) {
        // Se falhar ao renovar, fazer logout
        await _authService.logout();
        Get.offAllNamed('/login');
      }
    }
    
    return response;
  }

  static Future<Map<String, String>> getAuthHeaders() async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    final token = _storage.read('access_token');
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }
}