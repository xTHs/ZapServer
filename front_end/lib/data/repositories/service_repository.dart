import 'package:front_end/utils/helpers/app_logger_helper.dart';

import '../../core/network/api_client.dart';
import '../../features/services/models/service_model.dart';

abstract class IServiceRepository {
  Future<List<ServiceModel>> getServices();
  Future<ServiceModel> createService(Map<String, dynamic> serviceData);
  Future<List<ServiceModel>> searchServices({
    int? categoriaId,
    double? lat,
    double? lon,
    double? raioKm,
    int page = 1,
    int pageSize = 20,
  });
  Future<ServiceModel> getServiceById(int id);
  Future<ServiceModel> updateService(int id, Map<String, dynamic> serviceData);
  Future<void> deleteService(int id);
}

class ServiceRepository implements IServiceRepository {
  final ApiClient _apiClient = ApiClient();

  @override
  Future<List<ServiceModel>> getServices() async {
    try {
      // Tentar primeiro com autenticação
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/services/search',
        requiresAuth: true,
        queryParams: {'page': '1', 'pageSize': '100'},
      );

      AppLogger.i('Response getServices: $response');
      
      // Extrair dados da resposta
      List<dynamic> servicesJson = [];
      if (response['data'] is List) {
        servicesJson = response['data'];
      } else if (response['data'] != null) {
        servicesJson = response['data'];
      }
      
      AppLogger.i('Services JSON: $servicesJson');
      return servicesJson.map((json) => ServiceModel.fromJson(json)).toList();
    } catch (e) {
      AppLogger.e('Erro em getServices autenticado: $e');
      
      // Se falhar, tentar endpoint público
      try {
        final response = await _apiClient.get<Map<String, dynamic>>(
          '/public/services/search',
          requiresAuth: false,
          queryParams: {'page': '1', 'pageSize': '100'},
        );

        AppLogger.i('Response getServices público: $response');
        
        // Extrair dados da resposta
        List<dynamic> servicesJson = [];
        if (response['data'] is List) {
          servicesJson = response['data'];
        } else if (response['data'] != null) {
          servicesJson = response['data'];
        }
        
        AppLogger.i('Services JSON público: $servicesJson');
        return servicesJson.map((json) => ServiceModel.fromJson(json)).toList();
      } catch (publicError) {
        AppLogger.i('Erro em getServices público: $publicError');
        rethrow;
      }
    }
  }

  @override
  Future<ServiceModel> createService(Map<String, dynamic> serviceData) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/services',
      body: serviceData,
      requiresAuth: true,
    );

    final serviceJson = response['data'] ?? response;
    return ServiceModel.fromJson(serviceJson);
  }

  @override
  Future<List<ServiceModel>> searchServices({
    int? categoriaId,
    double? lat,
    double? lon,
    double? raioKm,
    int page = 1,
    int pageSize = 20,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };

    if (categoriaId != null) queryParams['categoria_id'] = categoriaId.toString();
    if (lat != null) queryParams['lat'] = lat.toString();
    if (lon != null) queryParams['lon'] = lon.toString();
    if (raioKm != null) queryParams['raio_km'] = raioKm.toString();

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services/search',
      queryParams: queryParams,
      requiresAuth: false,
    );

    final List<dynamic> servicesJson = response['services'] ?? response['data'] ?? [];
    return servicesJson.map((json) => ServiceModel.fromJson(json)).toList();
  }

  @override
  Future<ServiceModel> getServiceById(int id) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services/$id',
      requiresAuth: true,
    );

    final serviceJson = response['data'] ?? response;
    return ServiceModel.fromJson(serviceJson);
  }

  @override
  Future<ServiceModel> updateService(int id, Map<String, dynamic> serviceData) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      '/services/$id',
      body: serviceData,
      requiresAuth: true,
    );

    final serviceJson = response['data'] ?? response;
    return ServiceModel.fromJson(serviceJson);
  }

  @override
  Future<void> deleteService(int id) async {
    await _apiClient.delete('/services/$id', requiresAuth: true);
  }
}