import '../../features/authentication/models/auth_response_model.dart';
import '../../features/authentication/models/user_model.dart';
import 'package:get_storage/get_storage.dart';

class MockAuthService {
  final GetStorage _storage = GetStorage();

  // Mock Login - aceita qualquer email/senha válida
  Future<AuthResponseModel> login(LoginRequest request) async {
    await Future.delayed(const Duration(seconds: 1));

    if (request.email.isNotEmpty && request.senha.length >= 6) {
      final user = UserModel(
        id: 1,
        nome: 'Usuário Login',
        email: request.email,
        tipo: 'cliente',
        raioKm: 10,
        ativo: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final authResponse = AuthResponseModel(
        user: user,
        accessToken: 'mock_access_token_123',
        refreshToken: 'mock_refresh_token_456',
      );

      await _storage.write('access_token', authResponse.accessToken);
      await _storage.write('refresh_token', authResponse.refreshToken);
      await _storage.write('user', authResponse.user.toJson());

      return authResponse;
    } else {
      throw Exception('Email deve ser válido e senha deve ter pelo menos 6 caracteres');
    }
  }

  // Mock Register
  Future<AuthResponseModel> register(RegisterRequest request) async {
    await Future.delayed(const Duration(seconds: 1));

    final user = UserModel(
      id: 2,
      nome: request.nome,
      email: request.email,
      tipo: request.tipo,
      raioKm: request.raioKm ?? 10,
      ativo: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final authResponse = AuthResponseModel(
      user: user,
      accessToken: 'mock_access_token_789',
      refreshToken: 'mock_refresh_token_012',
    );

    await _storage.write('access_token', authResponse.accessToken);
    await _storage.write('refresh_token', authResponse.refreshToken);
    await _storage.write('user', authResponse.user.toJson());

    return authResponse;
  }

  Future<void> logout() async {
    await _storage.remove('access_token');
    await _storage.remove('refresh_token');
    await _storage.remove('user');
  }

  bool isLoggedIn() {
    return _storage.read('access_token') != null;
  }

  UserModel? getCurrentUser() {
    final userData = _storage.read('user');
    if (userData != null) {
      return UserModel.fromJson(Map<String, dynamic>.from(userData));
    }
    return null;
  }
}
