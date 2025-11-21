import 'package:get_storage/get_storage.dart';
import '../../core/network/api_client.dart';
import '../../features/authentication/models/auth_response_model.dart';
import '../../features/authentication/models/user_model.dart';
import '../../utils/constants/api_constants.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();
  final GetStorage _storage = GetStorage();

  // Login
  Future<AuthResponseModel> login(LoginRequest request) async {
    try {
      final data = await _apiClient.post<Map<String, dynamic>>(
        '/auth/login',
        body: request.toJson(),
      );

      final authResponse = AuthResponseModel.fromJson(data);
      
      // Salvar tokens no storage
      await _storage.write(ApiConstants.accessTokenKey, authResponse.accessToken);
      await _storage.write(ApiConstants.refreshTokenKey, authResponse.refreshToken);
      await _storage.write(ApiConstants.userDataKey, authResponse.user.toJson());
      
      return authResponse;
    } catch (e) {
      throw Exception('Erro ao fazer login: $e');
    }
  }

  // Registro
  Future<AuthResponseModel> register(RegisterRequest request) async {
    try {
      final data = await _apiClient.post<Map<String, dynamic>>(
        '/auth/register',
        body: request.toJson(),
      );

      final authResponse = AuthResponseModel.fromJson(data);
      
      // Salvar tokens no storage
      await _storage.write(ApiConstants.accessTokenKey, authResponse.accessToken);
      await _storage.write(ApiConstants.refreshTokenKey, authResponse.refreshToken);
      await _storage.write(ApiConstants.userDataKey, authResponse.user.toJson());
      
      return authResponse;
    } catch (e) {
      throw Exception('Erro ao registrar: $e');
    }
  }

  // Refresh Token (handled automatically by ApiClient)
  Future<AuthResponseModel> refreshToken() async {
    try {
      final refreshToken = _storage.read(ApiConstants.refreshTokenKey);
      if (refreshToken == null) {
        throw Exception('Token de refresh não encontrado');
      }

      final data = await _apiClient.post<Map<String, dynamic>>(
        '/auth/refresh',
        body: {'refreshToken': refreshToken},
      );

      final authResponse = AuthResponseModel.fromJson(data);
      
      // Atualizar tokens no storage
      await _storage.write(ApiConstants.accessTokenKey, authResponse.accessToken);
      await _storage.write(ApiConstants.refreshTokenKey, authResponse.refreshToken);
      await _storage.write(ApiConstants.userDataKey, authResponse.user.toJson());
      
      return authResponse;
    } catch (e) {
      throw Exception('Erro ao renovar token: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _apiClient.post('/auth/logout', requiresAuth: true);
    } catch (e) {
      // Mesmo se der erro na API, limpar dados locais
    } finally {
      // Limpar dados locais
      await _storage.remove(ApiConstants.accessTokenKey);
      await _storage.remove(ApiConstants.refreshTokenKey);
      await _storage.remove(ApiConstants.userDataKey);
      await _storage.remove('csrf_token');
      await _storage.remove('csrf_token_timestamp');
    }
  }

  // Obter usuário atual
  UserModel? getCurrentUser() {
    final userData = _storage.read(ApiConstants.userDataKey);
    if (userData != null) {
      return UserModel.fromJson(Map<String, dynamic>.from(userData));
    }
    return null;
  }

  // Verificar se está logado
  bool isLoggedIn() {
    return _storage.read(ApiConstants.accessTokenKey) != null;
  }

  // Obter dados do usuário da API
  Future<UserModel> getMe() async {
    try {
      final data = await _apiClient.get<Map<String, dynamic>>(
        '/auth/me',
        requiresAuth: true,
      );

      final user = UserModel.fromJson(data['user']);
      
      // Atualizar dados locais
      await _storage.write(ApiConstants.userDataKey, user.toJson());
      
      return user;
    } catch (e) {
      throw Exception('Erro ao obter dados do usuário: $e');
    }
  }
}