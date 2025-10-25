import 'dart:convert';
import '../../utils/http/http_client.dart';
import '../../features/authentication/models/user_model.dart';

class UserRepository {
  final HttpClient _httpClient = HttpClient();

  // Obter perfil do usuário
  Future<UserModel> getUserProfile() async {
    try {
      final response = await _httpClient.get('/auth/me', requiresAuth: true);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UserModel.fromJson(data['user']);
      } else {
        throw Exception('Erro ao obter perfil do usuário');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  // Atualizar perfil do usuário
  Future<UserModel> updateUserProfile(Map<String, dynamic> userData) async {
    try {
      final response = await _httpClient.put(
        '/users/profile',
        body: userData,
        requiresAuth: true,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UserModel.fromJson(data['user']);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error']['message'] ?? 'Erro ao atualizar perfil');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }
}