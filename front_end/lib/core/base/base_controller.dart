import 'package:get/get.dart';
import '../errors/app_exception.dart';
import '../mixins/loading_mixin.dart';
import '../../utils/constants/colors.dart';

abstract class BaseController extends GetxController with LoadingMixin {
  
  void showSuccessMessage(String message) {
    Get.snackbar(
      'Sucesso',
      message,
      backgroundColor: ConsColors.success,
      colorText: ConsColors.white,
      duration: const Duration(seconds: 3),
    );
  }
  
  void showErrorMessage(String message) {
    Get.snackbar(
      'Erro',
      message,
      backgroundColor: ConsColors.red,
      colorText: ConsColors.white,
      duration: const Duration(seconds: 5),
    );
  }
  
  void handleError(dynamic error, [String? defaultMessage]) {
    String message = defaultMessage ?? 'Erro inesperado';
    
    if (error is NetworkException) {
      message = '${error.message}\n\n💡 Verifique sua conexão';
    } else if (error is UnauthorizedException) {
      message = 'Credenciais inválidas';
    } else if (error is AppException) {
      message = error.message;
    }
    
    showErrorMessage(message);
  }
}