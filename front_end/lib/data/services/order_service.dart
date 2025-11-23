import 'package:get/get.dart';
import 'package:front_end/core/network/api_client.dart';

class OrderService {
  ApiClient get _apiClient => Get.find<ApiClient>();

  Future<List<Map<String, dynamic>>> getOpenOrders() async {
    final response = await _apiClient.get('/pedidos/abertos', requiresAuth: true);
    if (response is List) {
      return List<Map<String, dynamic>>.from(response);
    }
    return response['data'] != null ? List<Map<String, dynamic>>.from(response['data']) : [];
  }

  Future<List<Map<String, dynamic>>> getMyOrders() async {
    final response = await _apiClient.get('/pedidos/meus', requiresAuth: true);
    if (response is List) {
      return List<Map<String, dynamic>>.from(response);
    }
    return response['data'] != null ? List<Map<String, dynamic>>.from(response['data']) : [];
  }

  Future<Map<String, dynamic>> acceptOrder(int orderId) async {
    final response = await _apiClient.post('/pedidos/$orderId/aceitar', requiresAuth: true);
    return response;
  }

  Future<Map<String, dynamic>> rejectOrder(int orderId) async {
    final response = await _apiClient.post('/pedidos/$orderId/recusar', requiresAuth: true);
    return response;
  }

  Future<Map<String, dynamic>> cancelOrder(int orderId) async {
    final response = await _apiClient.post('/pedidos/$orderId/cancelar', requiresAuth: true);
    return response;
  }
}