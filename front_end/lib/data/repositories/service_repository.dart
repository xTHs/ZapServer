import 'package:get/get.dart';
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
  ApiClient get _apiClient => Get.find<ApiClient>();

  @override
  Future<List<ServiceModel>> getServices() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services/search',
      requiresAuth: false,
      queryParams: {'page': '1', 'pageSize': '20'},
    );

    final List<dynamic> servicesJson = response['services'] ?? response['data'] ?? [];
    return servicesJson.map((json) => ServiceModel.fromJson(json)).toList();
  }

  @override
  Future<ServiceModel> createService(Map<String, dynamic> serviceData) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/servicos',
      body: serviceData,
      requiresAuth: true,
    );

    return ServiceModel.fromJson(response['data'] ?? response);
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

    return ServiceModel.fromJson(response);
  }

  @override
  Future<ServiceModel> updateService(int id, Map<String, dynamic> serviceData) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      '/services/$id',
      body: serviceData,
      requiresAuth: true,
    );

    return ServiceModel.fromJson(response);
  }

  @override
  Future<void> deleteService(int id) async {
    await _apiClient.delete('/services/$id', requiresAuth: true);
  }
}