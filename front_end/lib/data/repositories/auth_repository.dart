import '../../core/network/api_client.dart';
import '../../features/authentication/models/auth_response_model.dart';
import '../../features/authentication/models/user_model.dart';
import 'package:get_storage/get_storage.dart';

abstract class IAuthRepository {
  Future<AuthResponseModel> login(LoginRequest request);
  Future<AuthResponseModel> loginDev(String email);
  Future<AuthResponseModel> register(RegisterRequest request);
  Future<void> logout();
  Future<UserModel> getMe();
  UserModel? getCurrentUser();
  bool isLoggedIn();
  Future<void> updateUserType(String tipo);
}

class AuthRepository implements IAuthRepository {
  final ApiClient _apiClient = ApiClient();
  final GetStorage _storage = GetStorage();

  @override
  Future<AuthResponseModel> login(LoginRequest request) async {
    final response = await _apiClient.post<Map<String, dynamic>>('/auth/login', body: request.toJson());

    final authResponse = AuthResponseModel.fromJson(response);
    await _saveAuthData(authResponse);
    return authResponse;
  }

  @override
  Future<AuthResponseModel> loginDev(String email) async {
    final response = await _apiClient.post<Map<String, dynamic>>('/auth/login-dev', body: {'email': email});

    final authResponse = AuthResponseModel.fromJson(response);
    await _saveAuthData(authResponse);
    return authResponse;
  }

  @override
  Future<AuthResponseModel> register(RegisterRequest request) async {
    final response = await _apiClient.post<Map<String, dynamic>>('/auth/register', body: request.toJson());

    final authResponse = AuthResponseModel.fromJson(response);
    await _saveAuthData(authResponse);
    return authResponse;
  }

  @override
  Future<void> logout() async {
    try {
      await _apiClient.post('/auth/logout', requiresAuth: true);
    } finally {
      await _clearAuthData();
    }
  }

  @override
  Future<UserModel> getMe() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/auth/me', requiresAuth: true);

    final user = UserModel.fromJson(response['user']);
    await _storage.write('user', user.toJson());
    return user;
  }

  @override
  UserModel? getCurrentUser() {
    final userData = _storage.read('user');
    if (userData != null) {
      return UserModel.fromJson(Map<String, dynamic>.from(userData));
    }
    return null;
  }

  @override
  bool isLoggedIn() {
    return _storage.read('access_token') != null;
  }

  Future<void> _saveAuthData(AuthResponseModel authResponse) async {
    print('Saving auth data...');
    print('Access Token: ${authResponse.accessToken}');
    print('Refresh Token: ${authResponse.refreshToken}');
    await _storage.write('access_token', authResponse.accessToken);
    await _storage.write('refresh_token', authResponse.refreshToken);
    await _storage.write('user', authResponse.user.toJson());
    print('Auth data saved successfully');

    final savedToken = _storage.read('access_token');
    print('Verification - Token in storage: $savedToken');
  }

  Future<void> _clearAuthData() async {
    await _storage.remove('access_token');
    await _storage.remove('refresh_token');
    await _storage.remove('user');
  }

  @override
  Future<void> updateUserType(String tipo) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/auth/switch-profile',
        body: {'tipo': tipo},
        requiresAuth: true,
      );

      print('Switch profile response: $response');
      final authResponse = AuthResponseModel.fromJson(response);
      await _saveAuthData(authResponse);
    } catch (e) {
      print('Error switching profile: $e');
      rethrow;
    }
  }
}
