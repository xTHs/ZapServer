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

  // Observables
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

  // Login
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

  // Registro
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

  // Logout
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
      handleError(e);
    }
  }

  // Obter dados atualizados do usuário
  Future<void> getMe() async {
    try {
      user.value = await _authRepository.getMe();
    } catch (e) {
      handleError(e);
    }
  }

  // Converter cliente em prestador
  Future<void> becomeProvider() async {
    try {
      await withLoading(() async {
        if (user.value != null && user.value!.tipo == 'cliente') {
          final updatedUser = UserModel(
            id: user.value!.id,
            nome: user.value!.nome,
            email: user.value!.email,
            tipo: 'prestador',
            latitude: user.value!.latitude,
            longitude: user.value!.longitude,
            raioKm: user.value!.raioKm,
            ativo: user.value!.ativo,
            createdAt: user.value!.createdAt,
            updatedAt: DateTime.now(),
          );
          
          user.value = updatedUser;
          
          showSuccessMessage('Agora você é um prestador de serviços!');
          Get.offAllNamed(NavigationMenu.route);
        }
      });
    } catch (e) {
      handleError(e);
    }
  }

  // Converter prestador em cliente
  Future<void> becomeClient() async {
    try {
      await withLoading(() async {
        if (user.value != null && user.value!.tipo == 'prestador') {
          final updatedUser = UserModel(
            id: user.value!.id,
            nome: user.value!.nome,
            email: user.value!.email,
            tipo: 'cliente',
            latitude: user.value!.latitude,
            longitude: user.value!.longitude,
            raioKm: user.value!.raioKm,
            ativo: user.value!.ativo,
            createdAt: user.value!.createdAt,
            updatedAt: DateTime.now(),
          );
          
          user.value = updatedUser;
          
          showSuccessMessage('Agora você é um cliente!');
          Get.offAllNamed(NavigationMenu.route);
        }
      });
    } catch (e) {
      handleError(e);
    }
  }
}