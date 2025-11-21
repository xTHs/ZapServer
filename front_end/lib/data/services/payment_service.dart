import 'package:front_end/core/network/api_client.dart';

class PaymentService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> createPayment({
    required int serviceId,
    required double amount,
    required String paymentMethod,
    String provider = 'mercadopago',
  }) async {
    return await _apiClient.post(
      '/payments',
      body: {
        'service_id': serviceId,
        'amount': amount,
        'payment_method': paymentMethod,
        'provider': provider,
      },
    );
  }

  Future<Map<String, dynamic>> getPaymentStatus(String paymentId) async {
    return await _apiClient.get(
      '/payments/$paymentId/status',
      requiresAuth: true,
    );
  }
}
