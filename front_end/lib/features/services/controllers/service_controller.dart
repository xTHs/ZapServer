import 'package:get/get.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../core/base/base_controller.dart';
import '../models/service_model.dart';
import '../../authentication/controllers/auth_controller.dart';

class ServiceController extends BaseController {
  static ServiceController get instance => Get.find();

  final IServiceRepository _serviceRepository;
  ServiceController(this._serviceRepository);

  // Observables
  final RxList<ServiceModel> services = <ServiceModel>[].obs;
  final RxBool isCreating = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadServices();
  }

  // Carregar serviços
  Future<void> loadServices() async {
    try {
      await withLoading(() async {
        final result = await _serviceRepository.getServices();
        services.value = result;
      });
    } catch (e) {
      handleError(e, 'Erro ao carregar serviços');
    }
  }

  // Criar serviço
  Future<void> createService({
    required String titulo,
    required String descricao,
    required int categoriaId,
    required String enderecoTexto,
    double? latitude,
    double? longitude,
    double? precoEstimado,
  }) async {
    try {
      // Validar role antes de criar
      final authController = Get.find<AuthController>();
      if (authController.user.value?.tipo != 'cliente') {
        throw Exception('Apenas clientes podem criar solicitações de serviço');
      }

      isCreating.value = true;

      final serviceData = {
        'titulo': titulo,
        'descricao': descricao,
        'categoria_id': categoriaId,
        'endereco_texto': enderecoTexto,
        'latitude': latitude,
        'longitude': longitude,
        'preco_estimado': precoEstimado,
      };

      final newService = await _serviceRepository.createService(serviceData);
      services.add(newService);

      showSuccessMessage('Serviço criado com sucesso!');
      Get.back();
    } catch (e) {
      handleError(e, 'Erro ao criar serviço');
    } finally {
      isCreating.value = false;
    }
  }

  // Buscar serviços por categoria
  Future<void> searchServices({
    int? categoriaId,
    double? lat,
    double? lon,
    double? raioKm,
  }) async {
    try {
      await withLoading(() async {
        final result = await _serviceRepository.searchServices(
          categoriaId: categoriaId,
          lat: lat,
          lon: lon,
          raioKm: raioKm,
        );
        services.value = result;
      });
    } catch (e) {
      handleError(e, 'Erro na busca');
    }
  }

  // Obter serviço por ID
  Future<ServiceModel?> getServiceById(int id) async {
    try {
      return await _serviceRepository.getServiceById(id);
    } catch (e) {
      handleError(e, 'Erro ao carregar serviço');
      return null;
    }
  }
}