import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../utils/constants/api_constants.dart';
import '../../core/network/api_client.dart';

class UploadService {
  final _storage = GetStorage();
  ApiClient get _apiClient => Get.find<ApiClient>();
  
  String get _baseUrl {
    if (kIsWeb || Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      return ApiConstants.baseUrl;
    } else {
      return ApiConstants.baseUrlEmulator;
    }
  }

  Future<List<Map<String, dynamic>>> uploadFiles({
    required List<File> files,
    required int serviceId,
  }) async {
    final token = _storage.read('access_token');
    final csrfToken = _storage.read('csrf_token');
    var uri = Uri.parse('$_baseUrl/uploads');
    var request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $token';
    if (csrfToken != null) {
      request.headers['x-csrf-token'] = csrfToken;
    }
    request.fields['service_id'] = serviceId.toString();

    for (var file in files) {
      request.files.add(await http.MultipartFile.fromPath('files', file.path));
    }

    var response = await request.send();
    var responseData = await response.stream.bytesToString();

    if (response.statusCode == 201 || response.statusCode == 200) {
      final json = jsonDecode(responseData);
      return List<Map<String, dynamic>>.from(json['files'] ?? []);
    } else {
      throw Exception('Erro ao fazer upload');
    }
  }

  Future<List<Map<String, dynamic>>> getServiceFiles(int serviceId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/uploads/service/$serviceId',
      requiresAuth: false,
    );
    return List<Map<String, dynamic>>.from(response['files'] ?? []);
  }

  Future<void> deleteFile(String fileId) async {
    await _apiClient.delete(
      '/uploads/$fileId',
      requiresAuth: true,
    );
  }
}
