import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/service_repository.dart';
import '../../data/services/public_service.dart';
import '../../features/authentication/controllers/auth_controller.dart';
import '../../features/services/controllers/service_controller.dart';
import '../../features/home/controllers/home_controller.dart';
import '../../features/payment/controllers/payment_controller.dart';
import '../../features/chat/controllers/chat_controller.dart';
import '../../features/upload/controllers/upload_controller.dart';
import '../../features/schedule/controllers/schedule_controller.dart';

class DependencyInjection {
  static void init() {
    // Services
    Get.lazyPut(() => PublicService());
    
    // Repositories
    Get.lazyPut<IAuthRepository>(() => AuthRepository());
    Get.lazyPut<IServiceRepository>(() => ServiceRepository());
    
    // Controllers
    Get.lazyPut(() => AuthController(Get.find<IAuthRepository>()));
    Get.lazyPut(() => ServiceController(Get.find<IServiceRepository>()));
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => PaymentController());
    Get.lazyPut(() => ChatController());
    Get.lazyPut(() => UploadController());
    Get.lazyPut(() => ScheduleController());
  }
}