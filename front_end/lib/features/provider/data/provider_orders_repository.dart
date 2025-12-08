import 'package:front_end/data/repositories/service_repository.dart';
import '../models/provider_order_model.dart';
import '../../services/models/service_model.dart';

class ProviderOrdersRepository {
  final IServiceRepository _serviceRepository;

  ProviderOrdersRepository(this._serviceRepository);

  Future<List<ProviderOrderModel>> getProviderOrders() async {
    final services = await _serviceRepository.getProviderOrders();
    return services
        .map((service) => ProviderOrderModel.fromServiceModel(
              service,
              clientName: 'Cliente ${service.clienteId}',
              categoryName: _getCategoryName(service.categoriaId),
            ))
        .toList();
  }

  Future<Map<String, dynamic>> getAvailableOrders({
    int? categoryId,
    double? latitude,
    double? longitude,
    double? raioKm,
    int page = 1,
    int pageSize = 20,
  }) async {
    return await _serviceRepository.getAvailableOrders(
      categoryId: categoryId,
      latitude: latitude,
      longitude: longitude,
      raioKm: raioKm,
      page: page,
      pageSize: pageSize,
    );
  }

  Future<List<ServiceModel>> getRecommendedOrders({
    double? latitude,
    double? longitude,
  }) async {
    return await _serviceRepository.getRecommendedOrders(
      latitude: latitude,
      longitude: longitude,
    );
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
