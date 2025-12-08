import 'package:get/get.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/base/base_controller.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';
import '../screens/navigation/navigation_menu.dart';
import '../screens/login/login.dart';
import '../../../features/services/controllers/service_controller.dart';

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
      print('DEBUG AuthController: User loaded from storage: ${user.value?.toJson()}');
    }
  }
  
  void reloadUser() {
    user.value = _authRepository.getCurrentUser();
    update();
    print('DEBUG AuthController: User reloaded: ${user.value?.toJson()}');
  }

  // Login
  Future<void> login(String email, String password) async {
    await withLoading(() async {
      final request = LoginRequest(email: email, senha: password);
      final response = await _authRepository.login(request);

      user.value = response.user;
      isLoggedIn.value = true;

      showSuccessMessage('Login realizado com sucesso!');
      Get.offAllNamed(NavigationMenu.route);
    }).catchError((e) {
      handleError(e);
      return null;
    });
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
    }).catchError((e) {
      handleError(e);
      return null;
    });
  }

  // Logout
  Future<void> logout() async {
    await withLoading(() async {
      await _authRepository.logout();

      user.value = null;
      isLoggedIn.value = false;

      showSuccessMessage('Logout realizado com sucesso!');
      Get.offAllNamed(LoginScreen.route);
    }).catchError((e) {
      handleError(e);
      return null;
    });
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
    await withLoading(() async {
      if (user.value != null && user.value!.tipo == 'cliente') {
        await _authRepository.updateUserType('prestador');
        
        // Limpar dados locais para forçar novo login
        await _authRepository.logout();
        user.value = null;
        isLoggedIn.value = false;
        
        showSuccessMessage('Agora você é um prestador! Faça login novamente.');
        Get.offAllNamed(LoginScreen.route);
      }
    }).catchError((e) {
      handleError(e);
      return null;
    });
  }

  // Converter prestador em cliente
  Future<void> becomeClient() async {
    await withLoading(() async {
      if (user.value != null && user.value!.tipo == 'prestador') {
        await _authRepository.updateUserType('cliente');
        
        // Limpar dados locais para forçar novo login
        await _authRepository.logout();
        user.value = null;
        isLoggedIn.value = false;
        
        showSuccessMessage('Agora você é um cliente! Faça login novamente.');
        Get.offAllNamed(LoginScreen.route);
      }
    }).catchError((e) {
      handleError(e);
      return null;
    });
  }

  // Atualizar perfil (nome)
  Future<void> updateProfile(String nome) async {
    await withLoading(() async {
      final updatedUser = await _authRepository.updateProfile(nome);
      user.value = updatedUser;
      update();
      
      showSuccessMessage('Perfil atualizado com sucesso!');
    }).catchError((e) {
      handleError(e);
      return null;
    });
  }

  // Atualizar telefone
  Future<void> updatePhone(String telefone) async {
    await withLoading(() async {
      final updatedUser = await _authRepository.updatePhone(telefone);
      user.value = updatedUser;
      update();
      
      showSuccessMessage('Telefone atualizado com sucesso!');
    }).catchError((e) {
      handleError(e);
      return null;
    });
  }

  // Excluir conta
  Future<void> deleteAccount() async {
    await withLoading(() async {
      await _authRepository.deleteAccount();
      
      user.value = null;
      isLoggedIn.value = false;
      
      showSuccessMessage('Conta excluída com sucesso!');
      Get.offAllNamed(LoginScreen.route);
    }).catchError((e) {
      handleError(e);
      return null;
    });
  }
}