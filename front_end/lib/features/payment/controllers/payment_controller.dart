import 'package:get/get.dart';
import 'package:front_end/core/base/base_controller.dart';
import 'package:front_end/data/services/payment_service.dart';
import 'package:front_end/data/services/payment_method_service.dart';
import 'package:front_end/features/payment/models/payment_model.dart';

class PaymentController extends BaseController {
  final PaymentService _paymentService = PaymentService();
  final PaymentMethodService _methodService = PaymentMethodService();

  final Rx<Payment?> currentPayment = Rx<Payment?>(null);
  final RxList<PaymentMethod> paymentMethods = <PaymentMethod>[].obs;
  final RxBool isProcessing = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadPaymentMethods();
  }

  Future<void> loadPaymentMethods() async {
    await withLoading(() async {
      final methods = await _methodService.getPaymentMethods();
      paymentMethods.value = methods.map((m) => PaymentMethod.fromJson(m)).toList();
    });
  }

  Future<Payment?> createPayment({
    required int serviceId,
    required double amount,
    required String paymentMethod,
  }) async {
    Payment? payment;
    isProcessing.value = true;
    
    try {
      final response = await _paymentService.createPayment(
        serviceId: serviceId,
        amount: amount,
        paymentMethod: paymentMethod,
      );
      
      payment = Payment.fromJson(response);
      currentPayment.value = payment;
      
      Get.snackbar('Sucesso', 'Pagamento criado com sucesso',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      handleError(e, 'Erro ao criar pagamento');
    } finally {
      isProcessing.value = false;
    }
    
    return payment;
  }

  Future<void> checkPaymentStatus(String paymentId) async {
    try {
      final response = await _paymentService.getPaymentStatus(paymentId);
      final payment = Payment.fromJson(response);
      currentPayment.value = payment;
    } catch (e) {
      handleError(e, 'Erro ao verificar status');
    }
  }

  Future<void> addCreditCard({
    required String number,
    required String holderName,
    required String expiryMonth,
    required String expiryYear,
    required String cvv,
  }) async {
    await withLoading(() async {
      await _methodService.addCreditCard(
        number: number,
        holderName: holderName,
        expiryMonth: expiryMonth,
        expiryYear: expiryYear,
        cvv: cvv,
      );
      
      await loadPaymentMethods();
      Get.snackbar('Sucesso', 'Cartão adicionado com sucesso',
          snackPosition: SnackPosition.BOTTOM);
    });
  }

  Future<void> addPixKey({
    required String pixKey,
    required String pixType,
  }) async {
    await withLoading(() async {
      await _methodService.addPixKey(pixKey: pixKey, pixType: pixType);
      
      await loadPaymentMethods();
      Get.snackbar('Sucesso', 'Chave PIX adicionada com sucesso',
          snackPosition: SnackPosition.BOTTOM);
    });
  }

  Future<void> deletePaymentMethod(int id) async {
    await withLoading(() async {
      await _methodService.deletePaymentMethod(id);
      await loadPaymentMethods();
      Get.snackbar('Sucesso', 'Método removido com sucesso',
          snackPosition: SnackPosition.BOTTOM);
    });
  }
}
