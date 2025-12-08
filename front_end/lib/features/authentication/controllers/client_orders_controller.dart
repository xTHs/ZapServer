import 'package:get/get.dart';
import 'package:front_end/data/services/service_api_service.dart';
import 'package:front_end/features/services/models/service_model.dart';

class ClientOrdersController extends GetxController {
  final ServiceApiService _serviceApiService = ServiceApiService();

  final orders = <ServiceModel>[].obs;
  final isLoading = false.obs;
  final error = Rx<String?>(null);

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      isLoading.value = true;
      error.value = null;
      final result = await _serviceApiService.getServices();
      orders.value = result;
    } catch (e) {
      error.value = 'Erro ao carregar pedidos: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> confirmService(int serviceId) async {
    try {
      isLoading.value = true;
      error.value = null;
      await _serviceApiService.completeService(serviceId);
      await loadOrders();
    } catch (e) {
      error.value = 'Erro ao confirmar serviço: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> cancelService(int serviceId, {String? reason}) async {
    try {
      isLoading.value = true;
      error.value = null;
      await _serviceApiService.cancelService(serviceId, reason: reason);
      await loadOrders();
    } catch (e) {
      error.value = 'Erro ao cancelar serviço: $e';
    } finally {
      isLoading.value = false;
    }
  }
}
