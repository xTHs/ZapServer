import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/service_repository.dart';
import '../../data/repositories/oferta_repository.dart';
import '../../data/services/public_service.dart';
import '../../features/authentication/controllers/auth_controller.dart';
import '../../features/services/controllers/service_controller.dart';
import '../../features/services/controllers/oferta_controller.dart';
import '../../features/home/controllers/home_controller.dart';
import '../../features/payment/controllers/payment_controller.dart';
import '../../features/chat/controllers/chat_controller.dart';
import '../../features/upload/controllers/upload_controller.dart';
import '../../features/schedule/controllers/schedule_controller.dart';

class DependencyInjection {
  static void init() {
    // Services
    Get.lazyPut(() => PublicService(), fenix: true);
    
    // Repositories
    Get.lazyPut<IAuthRepository>(() => AuthRepository(), fenix: true);
    Get.lazyPut<IServiceRepository>(() => ServiceRepository(), fenix: true);
    Get.lazyPut<IOfertaRepository>(() => OfertaRepository(), fenix: true);
    
    // Controllers
    Get.lazyPut(() => AuthController(Get.find<IAuthRepository>()), fenix: true);
    Get.lazyPut(() => ServiceController(Get.find<IServiceRepository>()), fenix: true);
    Get.lazyPut(() => OfertaController(Get.find<IOfertaRepository>()), fenix: true);
    Get.lazyPut(() => HomeController(), fenix: true);
    Get.lazyPut(() => PaymentController(), fenix: true);
    Get.lazyPut(() => ChatController(), fenix: true);
    Get.lazyPut(() => UploadController(), fenix: true);
    Get.lazyPut(() => ScheduleController(), fenix: true);
  }
}