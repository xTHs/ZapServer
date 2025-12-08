import 'dart:io';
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

  final RxList<ServiceModel> services = <ServiceModel>[].obs;
  final RxBool isCreating = false.obs;
  final RxList<File> selectedImages = <File>[].obs;
  final RxBool _isLoadingServices = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadServices();
  }

  Future<void> loadServices() async {
    if (_isLoadingServices.value) {
      print('Já existe uma requisição de serviços em andamento');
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

      if (selectedImages.isNotEmpty) {
        try {
          await _uploadService.uploadFiles(files: selectedImages, serviceId: newService.id);
          selectedImages.clear();
        } catch (e) {
          print('Erro ao fazer upload das imagens: $e');
        }
      }

      showSuccessMessage('Serviço criado com sucesso!');
      await loadServices();
      Get.offAllNamed('/navigation');
      Future.delayed(const Duration(milliseconds: 100), () {
        try {
          final navController = Get.find<NavigationController>();
          navController.selectedIndex.value = 2;
        } catch (e) {
          print('Erro ao mudar aba: $e');
        }
      });
    } catch (e, stackTrace) {
      print('Erro ao criar serviço: $e');
      print('Stack trace: $stackTrace');
      handleError(e, 'Erro ao criar serviço');
    } finally {
      isCreating.value = false;
    }
  }

  Future<void> searchServices({int? categoriaId, double? lat, double? lon, double? raioKm}) async {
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

  Future<ServiceModel?> getServiceById(int id) async {
    try {
      return await _serviceRepository.getServiceById(id);
    } catch (e) {
      handleError(e, 'Erro ao carregar serviço');
      return null;
    }
  }

  Future<void> updateService(int id, Map<String, dynamic> serviceData) async {
    try {
      isCreating.value = true;
      final updatedService = await _serviceRepository.updateService(id, serviceData);
      final index = services.indexWhere((s) => s.id == id);
      if (index != -1) {
        services[index] = updatedService;
        services.refresh();
      }

      if (selectedImages.isNotEmpty) {
        try {
          await _uploadService.uploadFiles(files: selectedImages, serviceId: id);
          selectedImages.clear();
        } catch (e) {
          print('Erro ao fazer upload das imagens: $e');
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

  Future<void> completeService(int id, String userType) async {
    try {
      await withLoading(() async {
        final updatedService = await _serviceRepository.completeService(id, userType);
        final index = services.indexWhere((s) => s.id == id);
        if (index != -1) {
          services[index] = updatedService;
          services.refresh();
        }
      }).catchError((e) {
        handleError(e, 'Erro ao concluir serviço');
        return null;
      });
    } catch (e) {
      handleError(e, 'Erro ao concluir serviço');
      rethrow;
    }
  }

  Future<void> cancelService(int id, String userType, String? reason) async {
    try {
      await withLoading(() async {
        final updatedService = await _serviceRepository.cancelService(id, userType, reason);
        final index = services.indexWhere((s) => s.id == id);
        if (index != -1) {
          services[index] = updatedService;
          services.refresh();
        }
      }).catchError((e) {
        handleError(e, 'Erro ao cancelar serviço');
        return null;
      });
    } catch (e) {
      handleError(e, 'Erro ao cancelar serviço');
      rethrow;
    }
  }
}
