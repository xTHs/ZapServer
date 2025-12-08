import '../../core/network/api_client.dart';
import '../../features/services/models/service_model.dart';

class ServiceApiService {
  final ApiClient _apiClient = ApiClient();

  Future<List<ServiceModel>> getServices() async {
    final data = await _apiClient.get<Map<String, dynamic>>('/services/search', requiresAuth: true);
    final List<dynamic> servicesJson = data['data'] ?? data['services'] ?? [];
    return servicesJson.map((json) => ServiceModel.fromJson(json)).toList();
  }

  Future<ServiceModel> createService(Map<String, dynamic> serviceData) async {
    final data = await _apiClient.post<Map<String, dynamic>>('/services', body: serviceData, requiresAuth: true);
    final service = data['data'] ?? data;
    return ServiceModel.fromJson(service);
  }

  Future<List<ServiceModel>> searchServices({
    int? categoriaId,
    double? lat,
    double? lon,
    double? raioKm,
    int page = 1,
    int pageSize = 20,
  }) async {
    final queryParams = <String, String>{'page': page.toString(), 'pageSize': pageSize.toString()};

    if (categoriaId != null) queryParams['categoria_id'] = categoriaId.toString();
    if (lat != null) queryParams['lat'] = lat.toString();
    if (lon != null) queryParams['lon'] = lon.toString();
    if (raioKm != null) queryParams['raio_km'] = raioKm.toString();

    final data = await _apiClient.get<Map<String, dynamic>>('/public/services/search', queryParams: queryParams);
    final List<dynamic> servicesJson = data['data'] ?? data['services'] ?? [];
    return servicesJson.map((json) => ServiceModel.fromJson(json)).toList();
  }

  Future<ServiceModel> getServiceById(int id) async {
    final data = await _apiClient.get<Map<String, dynamic>>('/public/services/$id');
    final service = data['data'] ?? data;
    return ServiceModel.fromJson(service);
  }

  Future<ServiceModel> updateService(int id, Map<String, dynamic> serviceData) async {
    final data = await _apiClient.put<Map<String, dynamic>>('/services/$id', body: serviceData, requiresAuth: true);
    final service = data['data'] ?? data;
    return ServiceModel.fromJson(service);
  }

  Future<void> deleteService(int id) async {
    await _apiClient.delete('/services/$id', requiresAuth: true);
  }

  Future<ServiceModel> completeService(int id) async {
    final data = await _apiClient.patch<Map<String, dynamic>>('/services/$id/complete', requiresAuth: true);
    final service = data['data'] ?? data;
    return ServiceModel.fromJson(service);
  }

  Future<ServiceModel> cancelService(int id, {String? reason}) async {
    final body = reason != null ? <String, dynamic>{'reason': reason} : <String, dynamic>{};
    final data = await _apiClient.patch<Map<String, dynamic>>('/services/$id/cancel', body: body, requiresAuth: true);
    final service = data['data'] ?? data;
    return ServiceModel.fromJson(service);
  }
}
