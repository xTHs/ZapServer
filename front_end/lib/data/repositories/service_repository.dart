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
  Future<ServiceModel> completeService(int id, String userType);
  Future<ServiceModel> cancelService(int id, String userType, String? reason);
  Future<List<ServiceModel>> getProviderOrders();
  Future<Map<String, dynamic>> getAvailableOrders({
    int? categoryId,
    double? latitude,
    double? longitude,
    double? raioKm,
    int page = 1,
    int pageSize = 20,
  });
  Future<List<ServiceModel>> getRecommendedOrders({
    double? latitude,
    double? longitude,
  });
}

class ServiceRepository implements IServiceRepository {
  final ApiClient _apiClient = ApiClient();

  @override
  Future<List<ServiceModel>> getServices() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/services/search',
        requiresAuth: true,
        queryParams: {'page': '1', 'pageSize': '100'},
      );

      print('Response getServices: $response');

      List<dynamic> servicesJson = [];
      if (response['data'] is List) {
        servicesJson = response['data'];
      } else if (response['data'] != null) {
        servicesJson = response['data'];
      }

      print('Services JSON: $servicesJson');
      return servicesJson.map((json) => ServiceModel.fromJson(json)).toList();
    } catch (e) {
      print('Erro em getServices autenticado: $e');

      try {
        final response = await _apiClient.get<Map<String, dynamic>>(
          '/public/services/search',
          requiresAuth: false,
          queryParams: {'page': '1', 'pageSize': '100'},
        );

        print('Response getServices público: $response');

        List<dynamic> servicesJson = [];
        if (response['data'] is List) {
          servicesJson = response['data'];
        } else if (response['data'] != null) {
          servicesJson = response['data'];
        }

        print('Services JSON público: $servicesJson');
        return servicesJson.map((json) => ServiceModel.fromJson(json)).toList();
      } catch (publicError) {
        print('Erro em getServices público: $publicError');
        rethrow;
      }
    }
  }

  @override
  Future<ServiceModel> createService(Map<String, dynamic> serviceData) async {
    final response = await _apiClient.post<Map<String, dynamic>>('/services', body: serviceData, requiresAuth: true);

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
    final queryParams = <String, String>{'page': page.toString(), 'pageSize': pageSize.toString()};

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
    final response = await _apiClient.get<Map<String, dynamic>>('/services/$id', requiresAuth: true);

    final serviceJson = response['data'] ?? response;
    return ServiceModel.fromJson(serviceJson);
  }

  @override
  Future<ServiceModel> updateService(int id, Map<String, dynamic> serviceData) async {
    final response = await _apiClient.put<Map<String, dynamic>>('/services/$id', body: serviceData, requiresAuth: true);

    final serviceJson = response['data'] ?? response;
    return ServiceModel.fromJson(serviceJson);
  }

  @override
  Future<void> deleteService(int id) async {
    await _apiClient.delete('/services/$id', requiresAuth: true);
  }

  @override
  Future<ServiceModel> completeService(int id, String userType) async {
    final response = await _apiClient.patch<Map<String, dynamic>>(
      '/services/$id/complete',
      requiresAuth: true,
    );

    final serviceJson = response['data'] ?? response;
    return ServiceModel.fromJson(serviceJson);
  }

  @override
  Future<ServiceModel> cancelService(int id, String userType, String? reason) async {
    final response = await _apiClient.patch<Map<String, dynamic>>(
      '/services/$id/cancel',
      body: {'reason': reason},
      requiresAuth: true,
    );

    final serviceJson = response['data'] ?? response;
    return ServiceModel.fromJson(serviceJson);
  }

  @override
  Future<List<ServiceModel>> getProviderOrders() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/services/provider/orders',
        requiresAuth: true,
      );

      final List<dynamic> servicesJson = response['data'] ?? [];
      return servicesJson.map((json) => ServiceModel.fromJson(json)).toList();
    } catch (e) {
      print('Erro ao buscar pedidos do prestador, tentando busca geral: $e');
      return getServices();
    }
  }

  @override
  Future<Map<String, dynamic>> getAvailableOrders({
    int? categoryId,
    double? latitude,
    double? longitude,
    double? raioKm,
    int page = 1,
    int pageSize = 20,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };

    if (categoryId != null) queryParams['categoria_id'] = categoryId.toString();
    if (latitude != null) queryParams['lat'] = latitude.toString();
    if (longitude != null) queryParams['lon'] = longitude.toString();
    if (raioKm != null) queryParams['raio_km'] = raioKm.toString();

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services/provider/available',
      queryParams: queryParams,
      requiresAuth: true,
    );

    return response;
  }

  @override
  Future<List<ServiceModel>> getRecommendedOrders({
    double? latitude,
    double? longitude,
  }) async {
    final queryParams = <String, String>{};

    if (latitude != null) queryParams['lat'] = latitude.toString();
    if (longitude != null) queryParams['lon'] = longitude.toString();

    final response = await _apiClient.get<Map<String, dynamic>>(
      '/services/provider/recommended',
      queryParams: queryParams,
      requiresAuth: true,
    );

    final List<dynamic> ordersJson = response['orders'] ?? [];
    return ordersJson.map((json) => ServiceModel.fromJson(json)).toList();
  }
}
