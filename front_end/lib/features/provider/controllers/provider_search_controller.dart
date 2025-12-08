import 'package:get/get.dart';
import '../../../core/base/base_controller.dart';
import '../../../data/repositories/service_repository.dart';
import '../../services/models/service_model.dart';
import '../data/provider_orders_repository.dart';

class ProviderSearchController extends BaseController {
  final IServiceRepository _serviceRepository;
  late final ProviderOrdersRepository _ordersRepository;

  final RxList<ServiceModel> availableOrders = <ServiceModel>[].obs;
  final RxList<ServiceModel> recommendedOrders = <ServiceModel>[].obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoadingAvailable = false.obs;
  final RxBool isLoadingRecommended = false.obs;
  final RxInt totalAvailable = 0.obs;

  ProviderSearchController(this._serviceRepository) {
    _ordersRepository = ProviderOrdersRepository(_serviceRepository);
  }

  @override
  void onInit() {
    super.onInit();
    loadRecommendedOrders();
    loadAvailableOrders();
  }

  Future<void> loadRecommendedOrders() async {
    try {
      isLoadingRecommended.value = true;
      await withLoading(() async {
        final orders = await _ordersRepository.getRecommendedOrders();
        recommendedOrders.value = orders;
      }).catchError((e) {
        handleError(e, 'Erro ao carregar recomendações');
        return null;
      });
    } finally {
      isLoadingRecommended.value = false;
    }
  }

  Future<void> loadAvailableOrders({int? categoryId}) async {
    try {
      isLoadingAvailable.value = true;
      await withLoading(() async {
        final result = await _ordersRepository.getAvailableOrders(
          categoryId: categoryId,
        );
        availableOrders.value = (result['data'] as List?)
                ?.map((json) => ServiceModel.fromJson(json))
                .toList() ??
            [];
        totalAvailable.value = result['total'] ?? 0;
      }).catchError((e) {
        handleError(e, 'Erro ao carregar pedidos disponíveis');
        return null;
      });
    } finally {
      isLoadingAvailable.value = false;
    }
  }

  Future<void> searchOrders(String query) async {
    if (query.isEmpty) {
      loadAvailableOrders();
      return;
    }

    try {
      isLoadingAvailable.value = true;
      searchQuery.value = query;
      await withLoading(() async {
        final result = await _ordersRepository.getAvailableOrders();
        availableOrders.value = (result['data'] as List?)
                ?.map((json) => ServiceModel.fromJson(json))
                .toList()
                .where((order) =>
                    order.titulo.toLowerCase().contains(query.toLowerCase()) ||
                    (order.descricao?.toLowerCase().contains(query.toLowerCase()) ?? false))
                .toList() ??
            [];
      }).catchError((e) {
        handleError(e, 'Erro ao buscar pedidos');
        return null;
      });
    } finally {
      isLoadingAvailable.value = false;
    }
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void filterByCategory(int categoryId) {
    loadAvailableOrders(categoryId: categoryId);
  }
}
