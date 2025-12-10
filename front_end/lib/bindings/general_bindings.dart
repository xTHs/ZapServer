import 'package:get/get.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/service_repository.dart';
import '../data/repositories/oferta_repository.dart';
import '../features/authentication/controllers/auth_controller.dart';
import '../features/services/controllers/service_controller.dart';
import '../features/services/controllers/oferta_controller.dart';

class GeneralBindings extends Bindings {
  @override
  void dependencies() {
    // Repositories
    Get.put<IAuthRepository>(AuthRepository());
    Get.put<IServiceRepository>(ServiceRepository());
    Get.put<IOfertaRepository>(OfertaRepository());
    
    // Controllers
    Get.put(AuthController(Get.find<IAuthRepository>()));
    Get.put(ServiceController(Get.find<IServiceRepository>()));
    Get.put(OfertaController(Get.find<IOfertaRepository>()));
  }
}