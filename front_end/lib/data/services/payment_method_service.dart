import 'package:front_end/core/network/api_client.dart';

class PaymentMethodService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> addCreditCard({
    required String number,
    required String holderName,
    required String expiryMonth,
    required String expiryYear,
    required String cvv,
  }) async {
    return await _apiClient.post(
      '/payment-methods/credit-card',
      body: {
        'number': number,
        'holder_name': holderName,
        'expiry_month': expiryMonth,
        'expiry_year': expiryYear,
        'cvv': cvv,
      },
      requiresAuth: true,
    );
  }

  Future<Map<String, dynamic>> addPixKey({required String pixKey, required String pixType}) async {
    return await _apiClient.post('/payment-methods/pix', body: {'pix_key': pixKey, 'pix_type': pixType}, requiresAuth: true);
  }

  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    final response = await _apiClient.get('/payment-methods', requiresAuth: true);
    return List<Map<String, dynamic>>.from(response['methods'] ?? []);
  }

  Future<void> deletePaymentMethod(int id) async {
    await _apiClient.delete('/payment-methods/$id', requiresAuth: true);
  }
}
