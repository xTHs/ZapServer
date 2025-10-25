import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import '../../utils/http/http_client.dart';
import '../../features/authentication/models/auth_response_model.dart';
import '../../features/authentication/models/user_model.dart';

class AuthService {
  final HttpClient _httpClient = HttpClient();
  final GetStorage _storage = GetStorage();

  // Login
  Future<AuthResponseModel> login(LoginRequest request) async {
    try {
      final response = await _httpClient.post(
        '/auth/login',
        body: request.toJson(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final authResponse = AuthResponseModel.fromJson(data);
        
        // Salvar tokens no storage
        await _storage.write('access_token', authResponse.accessToken);
        await _storage.write('refresh_token', authResponse.refreshToken);
        await _storage.write('user', authResponse.user.toJson());
        
        return authResponse;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error']['message'] ?? 'Erro no login');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  // Registro
  Future<AuthResponseModel> register(RegisterRequest request) async {
    try {
      final response = await _httpClient.post(
        '/auth/register',
        body: request.toJson(),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final authResponse = AuthResponseModel.fromJson(data);
        
        // Salvar tokens no storage
        await _storage.write('access_token', authResponse.accessToken);
        await _storage.write('refresh_token', authResponse.refreshToken);
        await _storage.write('user', authResponse.user.toJson());
        
        return authResponse;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error']['message'] ?? 'Erro no cadastro');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  // Refresh Token
  Future<AuthResponseModel> refreshToken() async {
    try {
      final refreshToken = _storage.read('refresh_token');
      if (refreshToken == null) {
        throw Exception('Token de refresh não encontrado');
      }

      final response = await _httpClient.post(
        '/auth/refresh',
        body: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final authResponse = AuthResponseModel.fromJson(data);
        
        // Atualizar tokens no storage
        await _storage.write('access_token', authResponse.accessToken);
        await _storage.write('refresh_token', authResponse.refreshToken);
        await _storage.write('user', authResponse.user.toJson());
        
        return authResponse;
      } else {
        throw Exception('Erro ao renovar token');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _httpClient.post('/auth/logout', body: {}, requiresAuth: true);
    } catch (e) {
      // Mesmo se der erro na API, limpar dados locais
    } finally {
      // Limpar dados locais
      await _storage.remove('access_token');
      await _storage.remove('refresh_token');
      await _storage.remove('user');
    }
  }

  // Obter usuário atual
  UserModel? getCurrentUser() {
    final userData = _storage.read('user');
    if (userData != null) {
      return UserModel.fromJson(Map<String, dynamic>.from(userData));
    }
    return null;
  }

  // Verificar se está logado
  bool isLoggedIn() {
    return _storage.read('access_token') != null;
  }

  // Obter dados do usuário da API
  Future<UserModel> getMe() async {
    try {
      final response = await _httpClient.get('/auth/me', requiresAuth: true);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = UserModel.fromJson(data['user']);
        
        // Atualizar dados locais
        await _storage.write('user', user.toJson());
        
        return user;
      } else {
        throw Exception('Erro ao obter dados do usuário');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }
}