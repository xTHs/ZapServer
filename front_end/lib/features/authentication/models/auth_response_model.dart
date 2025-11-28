import 'package:front_end/utils/helpers/app_logger_helper.dart';

import 'user_model.dart';

class AuthResponseModel {
  final UserModel user;
  final String accessToken;
  final String refreshToken;

  AuthResponseModel({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    AppLogger.i('AuthResponseModel.fromJson: $json');
    AppLogger.i('accessToken: ${json['accessToken']}');
    AppLogger.i('refreshToken: ${json['refreshToken']}');
    return AuthResponseModel(
      user: UserModel.fromJson(json['user']),
      accessToken: json['accessToken'],
      refreshToken: json['refreshToken'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }
}

class LoginRequest {
  final String email;
  final String senha;

  LoginRequest({
    required this.email,
    required this.senha,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'senha': senha,
    };
  }
}

class RegisterRequest {
  final String nome;
  final String email;
  final String telefone;
  final String senha;
  final String tipo;
  final double? latitude;
  final double? longitude;
  final int? raioKm;

  RegisterRequest({
    required this.nome,
    required this.email,
    required this.telefone,
    required this.senha,
    required this.tipo,
    this.latitude,
    this.longitude,
    this.raioKm,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'nome': nome,
      'email': email,
      'telefone': telefone,
      'senha': senha,
      'tipo': tipo,
    };

    if (latitude != null) data['latitude'] = latitude;
    if (longitude != null) data['longitude'] = longitude;
    if (raioKm != null) data['raio_km'] = raioKm;

    AppLogger.i('RegisterRequest.toJson(): $data');
    return data;
  }
}