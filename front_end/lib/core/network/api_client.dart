import 'dart:convert';
import 'dart:io';
import 'package:front_end/utils/helpers/app_logger_helper.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import '../errors/app_exception.dart';
import '../../utils/constants/api_constants.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  final GetStorage _storage = GetStorage();
  final http.Client _client = http.Client();

  Map<String, String> get _baseHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Map<String, String> _getHeaders({bool requiresAuth = false}) {
    final headers = Map<String, String>.from(_baseHeaders);
    
    if (requiresAuth) {
      final token = _storage.read(ApiConstants.accessTokenKey);
      AppLogger.i('Token from storage: $token');
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
        AppLogger.i('Authorization header added');
      } else {
        AppLogger.w('WARNING: No token found in storage!');
      }
    }
    
    // Add CSRF token if available
    final csrfToken = _storage.read('csrf_token');
    if (csrfToken != null) {
      headers['x-csrf-token'] = csrfToken;
    }
    
    return headers;
  }

  Future<T> get<T>(
    String endpoint, {
    bool requiresAuth = false,
    Map<String, String>? queryParams,
    int retryCount = 0,
  }) async {
    try {
      var uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final response = await _client
          .get(uri, headers: _getHeaders(requiresAuth: requiresAuth))
          .timeout(ApiConstants.connectTimeout);

      return _handleResponse<T>(response);
    } on UnauthorizedException catch (e) {
      // Auto-refresh token se 401 e tem refresh token
      if (requiresAuth && retryCount < 1) {
        final refreshed = await _tryRefreshToken();
        if (refreshed) {
          return get<T>(endpoint, requiresAuth: requiresAuth, queryParams: queryParams, retryCount: retryCount + 1);
        }
      }
      rethrow;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<T> post<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = false,
    int retryCount = 0,
  }) async {
    try {
      // Get CSRF token for mutations
      if (body != null && !endpoint.contains('/auth/login') && !endpoint.contains('/auth/register')) {
        await _ensureCsrfToken();
      }
      
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final bodyJson = body != null ? jsonEncode(body) : null;
      
      AppLogger.i('POST $uri');
      AppLogger.i('Headers: ${_getHeaders(requiresAuth: requiresAuth)}');
      AppLogger.i('Body: $bodyJson');
      
      final response = await _client
          .post(
            uri,
            headers: _getHeaders(requiresAuth: requiresAuth),
            body: bodyJson,
          )
          .timeout(ApiConstants.connectTimeout);

      return _handleResponse<T>(response);
    } on UnauthorizedException catch (e) {
      // Auto-refresh token se 401 e tem refresh token
      if (requiresAuth && retryCount < 1) {
        final refreshed = await _tryRefreshToken();
        if (refreshed) {
          return post<T>(endpoint, body: body, requiresAuth: requiresAuth, retryCount: retryCount + 1);
        }
      }
      rethrow;
    } on ForbiddenException catch (e) {
      // Renovar CSRF token se erro 403 relacionado a CSRF
      if (e.message.toLowerCase().contains('csrf') && retryCount < 1) {
        await _storage.remove('csrf_token');
        await _storage.remove('csrf_token_timestamp');
        await _ensureCsrfToken();
        return post<T>(endpoint, body: body, requiresAuth: requiresAuth, retryCount: retryCount + 1);
      }
      rethrow;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<T> put<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = false,
    int retryCount = 0,
  }) async {
    try {
      await _ensureCsrfToken();
      
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final response = await _client
          .put(
            uri,
            headers: _getHeaders(requiresAuth: requiresAuth),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConstants.connectTimeout);

      return _handleResponse<T>(response);
    } on UnauthorizedException catch (e) {
      if (requiresAuth && retryCount < 1) {
        final refreshed = await _tryRefreshToken();
        if (refreshed) {
          return put<T>(endpoint, body: body, requiresAuth: requiresAuth, retryCount: retryCount + 1);
        }
      }
      rethrow;
    } on ForbiddenException catch (e) {
      if (e.message.toLowerCase().contains('csrf') && retryCount < 1) {
        await _storage.remove('csrf_token');
        await _storage.remove('csrf_token_timestamp');
        await _ensureCsrfToken();
        return put<T>(endpoint, body: body, requiresAuth: requiresAuth, retryCount: retryCount + 1);
      }
      rethrow;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<T> patch<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = false,
    int retryCount = 0,
  }) async {
    try {
      await _ensureCsrfToken();
      
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final bodyJson = body != null ? jsonEncode(body) : null;
      
      AppLogger.i('PATCH $uri');
      AppLogger.i('Headers: ${_getHeaders(requiresAuth: requiresAuth)}');
      AppLogger.i('Body: $bodyJson');
      
      final response = await _client
          .patch(
            uri,
            headers: _getHeaders(requiresAuth: requiresAuth),
            body: bodyJson,
          )
          .timeout(ApiConstants.connectTimeout);

      AppLogger.i('PATCH Response: ${response.statusCode} - ${response.body}');
      return _handleResponse<T>(response);
    } on UnauthorizedException catch (e) {
      if (requiresAuth && retryCount < 1) {
        final refreshed = await _tryRefreshToken();
        if (refreshed) {
          return patch<T>(endpoint, body: body, requiresAuth: requiresAuth, retryCount: retryCount + 1);
        }
      }
      rethrow;
    } on ForbiddenException catch (e) {
      if (e.message.toLowerCase().contains('csrf') && retryCount < 1) {
        await _storage.remove('csrf_token');
        await _storage.remove('csrf_token_timestamp');
        await _ensureCsrfToken();
        return patch<T>(endpoint, body: body, requiresAuth: requiresAuth, retryCount: retryCount + 1);
      }
      rethrow;
    } catch (e) {
      AppLogger.e('PATCH Error: $e');
      throw _handleError(e);
    }
  }

  Future<void> delete(
    String endpoint, {
    bool requiresAuth = false,
    int retryCount = 0,
  }) async {
    try {
      await _ensureCsrfToken();
      
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final response = await _client
          .delete(uri, headers: _getHeaders(requiresAuth: requiresAuth))
          .timeout(ApiConstants.connectTimeout);

      _handleResponse(response);
    } on UnauthorizedException catch (e) {
      if (requiresAuth && retryCount < 1) {
        final refreshed = await _tryRefreshToken();
        if (refreshed) {
          return delete(endpoint, requiresAuth: requiresAuth, retryCount: retryCount + 1);
        }
      }
      rethrow;
    } on ForbiddenException catch (e) {
      if (e.message.toLowerCase().contains('csrf') && retryCount < 1) {
        await _storage.remove('csrf_token');
        await _storage.remove('csrf_token_timestamp');
        await _ensureCsrfToken();
        return delete(endpoint, requiresAuth: requiresAuth, retryCount: retryCount + 1);
      }
      rethrow;
    } catch (e) {
      throw _handleError(e);
    }
  }

  T _handleResponse<T>(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        if (response.body.isEmpty) return null as T;
        return jsonDecode(response.body) as T;
      case 204:
        return null as T;
      case 400:
        throw BadRequestException(_getErrorMessage(response));
      case 401:
        throw UnauthorizedException(_getErrorMessage(response));
      case 403:
        throw ForbiddenException(_getErrorMessage(response));
      case 404:
        throw NotFoundException(_getErrorMessage(response));
      case 409:
        throw ConflictException(_getErrorMessage(response));
      case 500:
        throw ServerException(_getErrorMessage(response));
      default:
        throw NetworkException('Erro inesperado: ${response.statusCode}');
    }
  }

  String _getErrorMessage(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      final errorMsg = data['error']?['message'] ?? data['message'] ?? 'Erro desconhecido';
      AppLogger.e('API Error Response: $data'); // Debug
      return errorMsg;
    } catch (e) {
      AppLogger.e('Failed to parse error: ${response.body}'); // Debug
      return 'Erro na resposta do servidor';
    }
  }

  AppException _handleError(dynamic error) {
    if (error is AppException) return error;
    
    if (error is SocketException) {
      return NetworkException('Sem conexão com a internet');
    }
    
    if (error is HttpException) {
      return NetworkException('Erro de rede');
    }
    
    return NetworkException('Erro inesperado: $error');
  }
  
  Future<void> _ensureCsrfToken() async {
    final existingToken = _storage.read('csrf_token');
    final lastFetch = _storage.read('csrf_token_timestamp');
    final now = DateTime.now().millisecondsSinceEpoch;
    
    // Renovar se não existir ou se passou mais de 1 hora (3600000 ms)
    if (existingToken == null || lastFetch == null || (now - lastFetch) > 3600000) {
      try {
        final response = await _client
            .get(
              Uri.parse('${ApiConstants.baseUrl}/auth/csrf-token'),
              headers: _baseHeaders,
            )
            .timeout(ApiConstants.connectTimeout);
        
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final csrfToken = data['csrfToken'];
          if (csrfToken != null) {
            await _storage.write('csrf_token', csrfToken);
            await _storage.write('csrf_token_timestamp', now);
          }
        }
      } catch (e) {
        // CSRF token is optional, continue without it
      }
    }
  }

  Future<bool> _tryRefreshToken() async {
    try {
      final refreshToken = _storage.read(ApiConstants.refreshTokenKey);
      if (refreshToken == null) return false;

      final response = await _client.post(
        Uri.parse('${ApiConstants.baseUrl}/auth/refresh'),
        headers: _baseHeaders,
        body: jsonEncode({'refreshToken': refreshToken}),
      ).timeout(ApiConstants.connectTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _storage.write(ApiConstants.accessTokenKey, data['accessToken']);
        await _storage.write(ApiConstants.refreshTokenKey, data['refreshToken']);
        return true;
      }
      
      // Se refresh falhou, limpar dados de autenticação
      await _clearAuthData();
      return false;
    } catch (e) {
      await _clearAuthData();
      return false;
    }
  }

  Future<void> _clearAuthData() async {
    await _storage.remove(ApiConstants.accessTokenKey);
    await _storage.remove(ApiConstants.refreshTokenKey);
    await _storage.remove(ApiConstants.userDataKey);
  }
}