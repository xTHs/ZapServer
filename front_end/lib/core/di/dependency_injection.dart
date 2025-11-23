import 'package:get/get.dart';
import '../../core/network/api_client.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/service_repository.dart';
import '../../data/services/public_service.dart';
import '../../data/services/order_service.dart';
import '../../data/services/upload_service.dart';
import '../../features/authentication/controllers/auth_controller.dart';
import '../../features/services/controllers/service_controller.dart';
import '../../features/home/controllers/home_controller.dart';
import '../../features/payment/controllers/payment_controller.dart';
import '../../features/chat/controllers/chat_controller.dart';
import '../../features/upload/controllers/upload_controller.dart';
import '../../features/schedule/controllers/schedule_controller.dart';
import '../../features/orders/controllers/order_controller.dart';

class DependencyInjection {
  static void init() {
    // Core Services (primeiro)
    Get.put(ApiClient());
    
    // Services
    Get.lazyPut(() => PublicService());
    Get.lazyPut(() => OrderService());
    Get.lazyPut(() => UploadService());
    
    // Repositories
    Get.lazyPut<IAuthRepository>(() => AuthRepository());
    Get.lazyPut<IServiceRepository>(() => ServiceRepository());
    
    // Controllers
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => AuthController(Get.find<IAuthRepository>()));
    Get.lazyPut(() => ServiceController(Get.find<IServiceRepository>()));
    Get.lazyPut(() => PaymentController());
    Get.lazyPut(() => ChatController());
    Get.lazyPut(() => UploadController());
    Get.lazyPut(() => ScheduleController());
    Get.lazyPut(() => OrderController());
  }
}