import 'package:get/get.dart';
import '../../../data/services/payment_method_service.dart';

class PaymentMethodController extends GetxController {
  final PaymentMethodService _service = PaymentMethodService();

  final paymentMethods = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final errorMessage = Rx<String?>(null);

  @override
  void onInit() {
    super.onInit();
    loadPaymentMethods();
  }

  Future<void> loadPaymentMethods() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;
      paymentMethods.value = await _service.getPaymentMethods();
    } catch (e) {
      errorMessage.value = 'Não foi possível carregar seus cartões. Tente novamente mais tarde.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addCreditCard({
    required String number,
    required String holderName,
    required String expiryMonth,
    required String expiryYear,
    required String cvv,
  }) async {
    try {
      isLoading.value = true;
      await _service.addCreditCard(
        number: number,
        holderName: holderName,
        expiryMonth: expiryMonth,
        expiryYear: expiryYear,
        cvv: cvv,
      );
      Get.back();
      Get.snackbar('Sucesso', 'Cartão adicionado com sucesso');
      await loadPaymentMethods();
    } catch (e) {
      Get.snackbar('Erro', 'Não foi possível adicionar o cartão. Tente novamente.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deletePaymentMethod(int id) async {
    try {
      await _service.deletePaymentMethod(id);
      Get.snackbar('Sucesso', 'Método removido com sucesso');
      await loadPaymentMethods();
    } catch (e) {
      Get.snackbar('Erro', 'Não foi possível remover o método. Tente novamente.');
    }
  }
}
