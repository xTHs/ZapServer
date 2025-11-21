import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';

class HttpClient {
  // static const String baseUrl = 'http://10.0.2.2:8847/api/v1'; // Para Android Emulator
  static const String baseUrl = 'http://localhost:8847/api/v1'; // Para Web/Desktop
  final GetStorage _storage = GetStorage();

  Future<Map<String, String>> _getHeaders({bool requiresAuth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requiresAuth) {
      final token = _storage.read('access_token');
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    // Add CSRF token for web
    final csrfToken = _storage.read('csrf_token');
    if (csrfToken != null) {
      headers['x-csrf-token'] = csrfToken;
    }

    return headers;
  }

  Future<http.Response> get(String endpoint, {bool requiresAuth = false}) async {
    final headers = await _getHeaders(requiresAuth: requiresAuth);
    final uri = Uri.parse('$baseUrl$endpoint');
    
    return await http.get(uri, headers: headers);
  }

  Future<http.Response> post(String endpoint, {
    required Map<String, dynamic> body,
    bool requiresAuth = false,
  }) async {
    try {
      final headers = await _getHeaders(requiresAuth: requiresAuth);
      final uri = Uri.parse('$baseUrl$endpoint');
      
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));
      
      return response;
    } catch (e) {
      throw Exception('Erro de conexão: Verifique se a API está rodando em $baseUrl');
    }
  }

  Future<http.Response> put(String endpoint, {
    required Map<String, dynamic> body,
    bool requiresAuth = false,
  }) async {
    final headers = await _getHeaders(requiresAuth: requiresAuth);
    final uri = Uri.parse('$baseUrl$endpoint');
    
    return await http.put(
      uri,
      headers: headers,
      body: jsonEncode(body),
    );
  }

  Future<http.Response> delete(String endpoint, {bool requiresAuth = false}) async {
    final headers = await _getHeaders(requiresAuth: requiresAuth);
    final uri = Uri.parse('$baseUrl$endpoint');
    
    return await http.delete(uri, headers: headers);
  }
}