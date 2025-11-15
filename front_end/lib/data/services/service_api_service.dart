import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/constants/api_constants.dart';
import '../../features/services/models/service_model.dart';
import 'package:get_storage/get_storage.dart';

class ServiceApiService {
  final GetStorage _storage = GetStorage();

  String? get _token => _storage.read(ApiConstants.accessTokenKey);

  Map<String, String> get _headers => {
    ...ApiConstants.defaultHeaders,
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // Obter serviços
  Future<List<ServiceModel>> getServices() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.servicesEndpoint}'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> servicesJson = data['services'] ?? data;
        return servicesJson.map((json) => ServiceModel.fromJson(json)).toList();
      } else {
        throw Exception('Erro ao carregar serviços');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  // Criar serviço
  Future<ServiceModel> createService(Map<String, dynamic> serviceData) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.servicesEndpoint}'),
        headers: _headers,
        body: jsonEncode(serviceData),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return ServiceModel.fromJson(data);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error']['message'] ?? 'Erro ao criar serviço');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  // Buscar serviços
  Future<List<ServiceModel>> searchServices({
    int? categoriaId,
    double? lat,
    double? lon,
    double? raioKm,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'pageSize': pageSize.toString(),
      };

      if (categoriaId != null) queryParams['categoria_id'] = categoriaId.toString();
      if (lat != null) queryParams['lat'] = lat.toString();
      if (lon != null) queryParams['lon'] = lon.toString();
      if (raioKm != null) queryParams['raio_km'] = raioKm.toString();

      final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.servicesEndpoint}/search')
          .replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> servicesJson = data['services'] ?? data['data'] ?? data;
        return servicesJson.map((json) => ServiceModel.fromJson(json)).toList();
      } else {
        throw Exception('Erro na busca de serviços');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  // Obter serviço por ID
  Future<ServiceModel> getServiceById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.servicesEndpoint}/$id'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ServiceModel.fromJson(data);
      } else {
        throw Exception('Serviço não encontrado');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  // Atualizar serviço
  Future<ServiceModel> updateService(int id, Map<String, dynamic> serviceData) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.servicesEndpoint}/$id'),
        headers: _headers,
        body: jsonEncode(serviceData),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ServiceModel.fromJson(data);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error']['message'] ?? 'Erro ao atualizar serviço');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  // Deletar serviço
  Future<void> deleteService(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.servicesEndpoint}/$id'),
        headers: _headers,
      );

      if (response.statusCode != 204) {
        final error = jsonDecode(response.body);
        throw Exception(error['error']['message'] ?? 'Erro ao deletar serviço');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }
}