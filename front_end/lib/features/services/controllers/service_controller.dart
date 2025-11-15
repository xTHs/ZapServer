import 'package:get/get.dart';
import '../../../data/services/service_api_service.dart';
import '../../../utils/constants/colors.dart';
import '../models/service_model.dart';

class ServiceController extends GetxController {
  static ServiceController get instance => Get.find();

  final ServiceApiService _serviceApiService = ServiceApiService();

  // Observables
  final RxList<ServiceModel> services = <ServiceModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isCreating = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadServices();
  }

  // Carregar serviços
  Future<void> loadServices() async {
    try {
      isLoading.value = true;
      final result = await _serviceApiService.getServices();
      services.value = result;
    } catch (e) {
      Get.snackbar(
        'Erro',
        'Erro ao carregar serviços: ${e.toString()}',
        backgroundColor: ConsColors.red,
        colorText: ConsColors.white,
      );
    } finally {
      isLoading.value = false;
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
      isCreating.value = true;

      final serviceData = {
        'titulo': titulo,
        'descricao': descricao,
        'categoria_id': categoriaId,
        'endereco_texto': enderecoTexto,
        'latitude': latitude,
        'longitude': longitude,
        'preco_estimado': precoEstimado,
        'status': 'draft',
      };

      final newService = await _serviceApiService.createService(serviceData);
      services.add(newService);

      Get.snackbar(
        'Sucesso',
        'Serviço criado com sucesso!',
        backgroundColor: ConsColors.success,
        colorText: ConsColors.white,
      );

      Get.back(); // Voltar para tela anterior
    } catch (e) {
      Get.snackbar(
        'Erro',
        'Erro ao criar serviço: ${e.toString()}',
        backgroundColor: ConsColors.red,
        colorText: ConsColors.white,
      );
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
      isLoading.value = true;
      final result = await _serviceApiService.searchServices(
        categoriaId: categoriaId,
        lat: lat,
        lon: lon,
        raioKm: raioKm,
      );
      services.value = result;
    } catch (e) {
      Get.snackbar(
        'Erro',
        'Erro na busca: ${e.toString()}',
        backgroundColor: ConsColors.red,
        colorText: ConsColors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Obter serviço por ID
  Future<ServiceModel?> getServiceById(int id) async {
    try {
      return await _serviceApiService.getServiceById(id);
    } catch (e) {
      Get.snackbar(
        'Erro',
        'Erro ao carregar serviço: ${e.toString()}',
        backgroundColor: ConsColors.red,
        colorText: ConsColors.white,
      );
      return null;
    }
  }
}