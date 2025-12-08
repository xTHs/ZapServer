import 'package:get/get.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/base/base_controller.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';
import '../screens/navigation/navigation_menu.dart';
import '../screens/login/login.dart';

class AuthController extends BaseController {
  static AuthController get instance => Get.find();

  final IAuthRepository _authRepository;
  AuthController(this._authRepository);

  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final RxBool isLoggedIn = false.obs;

  @override
  void onInit() {
    super.onInit();
    _checkLoginStatus();
  }

  void _checkLoginStatus() {
    isLoggedIn.value = _authRepository.isLoggedIn();
    if (isLoggedIn.value) {
      user.value = _authRepository.getCurrentUser();
    }
  }

  Future<void> login(String email, String password) async {
    try {
      await withLoading(() async {
        final request = LoginRequest(email: email, senha: password);
        final response = await _authRepository.login(request);

        user.value = response.user;
        isLoggedIn.value = true;

        showSuccessMessage('Login realizado com sucesso!');
        Get.offAllNamed(NavigationMenu.route);
      });
    } catch (e) {
      handleError(e);
    }
  }

  Future<void> loginDev(String email) async {
    try {
      await withLoading(() async {
        final response = await _authRepository.loginDev(email);

        user.value = response.user;
        isLoggedIn.value = true;

        showSuccessMessage('Login dev realizado com sucesso!');
        Get.offAllNamed(NavigationMenu.route);
      });
    } catch (e) {
      handleError(e);
    }
  }

  Future<void> register({
    required String nome,
    required String email,
    required String telefone,
    required String senha,
    required String tipo,
    double? latitude,
    double? longitude,
    int? raioKm,
  }) async {
    try {
      await withLoading(() async {
        final request = RegisterRequest(
          nome: nome,
          email: email,
          telefone: telefone,
          senha: senha,
          tipo: tipo,
          latitude: latitude,
          longitude: longitude,
          raioKm: raioKm,
        );

        final response = await _authRepository.register(request);

        user.value = response.user;
        isLoggedIn.value = true;

        showSuccessMessage('Cadastro realizado com sucesso!');
        Get.offAllNamed(NavigationMenu.route);
      });
    } catch (e) {
      handleError(e);
    }
  }

  Future<void> logout() async {
    try {
      await withLoading(() async {
        await _authRepository.logout();

        user.value = null;
        isLoggedIn.value = false;

        showSuccessMessage('Logout realizado com sucesso!');
        Get.offAllNamed(LoginScreen.route);
      });
    } catch (e) {
      user.value = null;
      isLoggedIn.value = false;
      Get.offAllNamed(LoginScreen.route);
    }
  }

  Future<void> getMe() async {
    try {
      user.value = await _authRepository.getMe();
    } catch (e) {
      handleError(e);
    }
  }

  Future<void> becomeProvider() async {
    if (user.value != null) {
      await _authRepository.updateUserType('prestador');
      final updatedUser = _authRepository.getCurrentUser();
      user.value = updatedUser;
      user.refresh();
      showSuccessMessage('Agora você está usando o perfil de prestador!');
      Get.offAllNamed(NavigationMenu.route);
    }
  }

  Future<void> becomeClient() async {
    if (user.value != null) {
      await _authRepository.updateUserType('cliente');
      final updatedUser = _authRepository.getCurrentUser();
      user.value = updatedUser;
      user.refresh();
      showSuccessMessage('Agora você está usando o perfil de cliente!');
      Get.offAllNamed(NavigationMenu.route);
    }
  }
}
