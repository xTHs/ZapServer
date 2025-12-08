import 'dart:io';
import 'package:front_end/utils/helpers/app_logger_helper.dart';
import 'package:get/get.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../data/services/upload_service.dart';
import '../../../core/base/base_controller.dart';
import '../models/service_model.dart';
import '../../authentication/controllers/auth_controller.dart';
import '../../authentication/screens/navigation/navigation_menu.dart';

class ServiceController extends BaseController {
  static ServiceController get instance => Get.find();

  final IServiceRepository _serviceRepository;
  final UploadService _uploadService = UploadService();
  ServiceController(this._serviceRepository);

  // Observables
  final RxList<ServiceModel> services = <ServiceModel>[].obs;
  final RxBool isCreating = false.obs;
  final RxList<File> selectedImages = <File>[].obs;
  final RxBool _isLoadingServices = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadServices();
  }

  // Carregar serviços
  Future<void> loadServices() async {
    if (_isLoadingServices.value) {
      AppLogger.e('Já existe uma requisição de serviços em andamento');
      return;
    }
    
    _isLoadingServices.value = true;
    try {
      await withLoading(() async {
        final result = await _serviceRepository.getServices();
        services.value = result;
      }).catchError((e) {
        handleError(e, 'Erro ao carregar serviços');
        return null;
      });
    } finally {
      _isLoadingServices.value = false;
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
        showErrorMessage('Apenas clientes podem criar solicitações de serviço');
        return;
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

      // Upload de imagens se houver
      if (selectedImages.isNotEmpty) {
        try {
          await _uploadService.uploadFiles(
            files: selectedImages,
            serviceId: newService.id,
          );
          selectedImages.clear();
        } catch (e) {
          AppLogger.e('Erro ao fazer upload das imagens: $e');
          // Não bloqueia a criação do serviço se upload falhar
        }
      }

      showSuccessMessage('Serviço criado com sucesso!');
      // Recarregar lista de serviços
      await loadServices();
      // Navegar para NavigationMenu e selecionar aba de serviços
      Get.offAllNamed('/navigation');
      Future.delayed(const Duration(milliseconds: 100), () {
        try {
          final navController = Get.find<NavigationController>();
          navController.selectedIndex.value = 2;
        } catch (e) {
          AppLogger.e('Erro ao mudar aba: $e');
        }
      });
    } catch (e, stackTrace) {
      AppLogger.e('Erro ao criar serviço: $e');
      AppLogger.e('Stack trace: $stackTrace');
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
    await withLoading(() async {
      final result = await _serviceRepository.searchServices(
        categoriaId: categoriaId,
        lat: lat,
        lon: lon,
        raioKm: raioKm,
      );
      services.value = result;
    }).catchError((e) {
      handleError(e, 'Erro na busca');
      return null;
    });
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

  // Atualizar serviço
  Future<void> updateService(int id, Map<String, dynamic> serviceData) async {
    try {
      isCreating.value = true;
      final updatedService = await _serviceRepository.updateService(id, serviceData);
      final index = services.indexWhere((s) => s.id == id);
      if (index != -1) {
        services[index] = updatedService;
        services.refresh();
      }
      
      // Upload de imagens se houver
      if (selectedImages.isNotEmpty) {
        try {
          await _uploadService.uploadFiles(
            files: selectedImages,
            serviceId: id,
          );
          selectedImages.clear();
        } catch (e) {
          AppLogger.e('Erro ao fazer upload das imagens: $e');
        }
      }
      
      showSuccessMessage('Serviço atualizado com sucesso!');
      await loadServices();
    } catch (e) {
      handleError(e, 'Erro ao atualizar serviço');
      rethrow;
    } finally {
      isCreating.value = false;
    }
  }

  // Deletar serviço
  Future<void> deleteService(int id) async {
    try {
      await _serviceRepository.deleteService(id);
      services.removeWhere((s) => s.id == id);
      showSuccessMessage('Serviço deletado com sucesso!');
    } catch (e) {
      handleError(e, 'Erro ao deletar serviço');
      rethrow;
    }
  }

  // Atualizar status do serviço (prestadores)
  Future<void> updateServiceStatus(int id, String status) async {
    try {
      final response = await _serviceRepository.updateServiceStatus(id, status);
      final index = services.indexWhere((s) => s.id == id);
      if (index != -1) {
        services[index] = response;
        services.refresh();
      }
      showSuccessMessage('Status atualizado com sucesso!');
      await loadServices();
    } catch (e) {
      handleError(e, 'Erro ao atualizar status');
      rethrow;
    }
  }
}