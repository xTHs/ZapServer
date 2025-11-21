import 'package:get/get.dart';

mixin LoadingMixin on GetxController {
  final RxBool _isLoading = false.obs;
  bool get isLoading => _isLoading.value;
  
  Future<T> withLoading<T>(Future<T> Function() operation) async {
    try {
      _isLoading.value = true;
      return await operation();
    } finally {
      _isLoading.value = false;
    }
  }
  
  void setLoading(bool loading) {
    _isLoading.value = loading;
  }
}