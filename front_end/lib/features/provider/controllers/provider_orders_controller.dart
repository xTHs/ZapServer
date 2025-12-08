import 'package:get/get.dart';
import '../../../core/base/base_controller.dart';
import '../../../data/repositories/service_repository.dart';
import '../../authentication/controllers/auth_controller.dart';
import '../../services/models/service_model.dart';
import '../models/provider_order_model.dart';

class ProviderOrdersController extends BaseController {
  static ProviderOrdersController get instance => Get.find();

  final IServiceRepository _serviceRepository;
  ProviderOrdersController(this._serviceRepository);

  final RxList<ProviderOrderModel> allOrders = <ProviderOrderModel>[].obs;
  final RxList<ProviderOrderModel> activeOrders = <ProviderOrderModel>[].obs;
  final RxList<ProviderOrderModel> completedOrders = <ProviderOrderModel>[].obs;
  final RxList<ProviderOrderModel> cancelledOrders = <ProviderOrderModel>[].obs;

  final RxString selectedFilter = 'active'.obs;
  final RxBool isLoadingOrders = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadProviderOrders();
  }

  Future<void> loadProviderOrders() async {
    try {
      isLoadingOrders.value = true;
      await withLoading(() async {
        final user = AuthController.instance.user.value;
        final isPrestador = user?.tipo == 'prestador';
        
        final services = isPrestador 
            ? await _serviceRepository.getProviderOrders()
            : await _serviceRepository.getServices();

        final orders = services
            .where((service) => isPrestador 
                ? service.prestadorId == user?.id 
                : service.clienteId == user?.id)
            .map((service) => ProviderOrderModel.fromServiceModel(
              service,
              clientName: 'Cliente ${service.clienteId}',
              categoryName: _getCategoryName(service.categoriaId),
            ))
            .toList();

        allOrders.value = orders;
        _filterOrders();
      }).catchError((e) {
        handleError(e, 'Erro ao carregar pedidos');
        return null;
      });
    } finally {
      isLoadingOrders.value = false;
    }
  }

  void _filterOrders() {
    activeOrders.clear();
    completedOrders.clear();
    cancelledOrders.clear();

    for (var order in allOrders) {
      if (order.isActive) {
        activeOrders.add(order);
      } else if (order.isCompleted) {
        completedOrders.add(order);
      } else if (order.isCancelled) {
        cancelledOrders.add(order);
      }
    }

    activeOrders.sort((a, b) => b.service.updatedAt.compareTo(a.service.updatedAt));
    completedOrders.sort((a, b) => b.service.updatedAt.compareTo(a.service.updatedAt));
    cancelledOrders.sort((a, b) => b.service.updatedAt.compareTo(a.service.updatedAt));
  }

  List<ProviderOrderModel> getFilteredOrders() {
    switch (selectedFilter.value) {
      case 'completed':
        return completedOrders;
      case 'cancelled':
        return cancelledOrders;
      default:
        return activeOrders;
    }
  }

  Future<void> startService(int serviceId) async {
    try {
      await withLoading(() async {
        await _serviceRepository.updateService(serviceId, {'status': 'in_progress'});
        await loadProviderOrders();
        showSuccessMessage('Serviço iniciado!');
      }).catchError((e) {
        handleError(e, 'Erro ao iniciar serviço');
        return null;
      });
    } catch (e) {
      handleError(e, 'Erro ao iniciar serviço');
    }
  }

  Future<void> completeService(int serviceId) async {
    try {
      await withLoading(() async {
        await _serviceRepository.completeService(serviceId, 'prestador');
        await loadProviderOrders();
        showSuccessMessage('Serviço marcado como concluído. Aguardando confirmação do cliente.');
      }).catchError((e) {
        handleError(e, 'Erro ao concluir serviço');
        return null;
      });
    } catch (e) {
      handleError(e, 'Erro ao concluir serviço');
    }
  }

  Future<void> cancelService(int serviceId, String reason) async {
    try {
      await withLoading(() async {
        await _serviceRepository.cancelService(serviceId, 'prestador', reason);
        await loadProviderOrders();
        showSuccessMessage('Serviço cancelado.');
      }).catchError((e) {
        handleError(e, 'Erro ao cancelar serviço');
        return null;
      });
    } catch (e) {
      handleError(e, 'Erro ao cancelar serviço');
    }
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  String _getCategoryName(int categoryId) {
    const categories = {
      1: 'Limpeza',
      2: 'Encanamento',
      3: 'Elétrica',
      4: 'Pintura',
      5: 'Carpintaria',
      6: 'Jardinagem',
      7: 'Reparos Gerais',
    };
    return categories[categoryId] ?? 'Serviço';
  }
}
