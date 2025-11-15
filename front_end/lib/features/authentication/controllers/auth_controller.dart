import 'package:get/get.dart';
import '../../../data/services/auth_service.dart';
import '../../../utils/constants/colors.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';
import '../screens/navigation/navigation_menu.dart';
import '../screens/login/login.dart';

class AuthController extends GetxController {
  static AuthController get instance => Get.find();

  final AuthService _authService = AuthService();

  // Observables
  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isLoggedIn = false.obs;

  @override
  void onInit() {
    super.onInit();
    _checkLoginStatus();
  }

  void _checkLoginStatus() {
    isLoggedIn.value = _authService.isLoggedIn();
    if (isLoggedIn.value) {
      user.value = _authService.getCurrentUser();
    }
  }

  // Login
  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;

      final request = LoginRequest(email: email, senha: password);
      final response = await _authService.login(request);

      user.value = response.user;
      isLoggedIn.value = true;

      Get.snackbar(
        'Sucesso',
        'Login realizado com sucesso!',
        backgroundColor: ConsColors.success,
        colorText: ConsColors.white,
      );

      // Navegar para a tela principal
      Get.offAllNamed(NavigationMenu.route);
    } catch (e) {
      String errorMessage = e.toString().replaceAll('Exception: ', '');
      
      // Se for erro de conexão, dar dica específica
      if (errorMessage.contains('conexão') || errorMessage.contains('fetch')) {
        errorMessage += '\n\n💡 Dicas:\n• Verifique se a API está rodando\n• Tente reiniciar o emulador\n• Verifique a URL da API';
      }
      
      Get.snackbar(
        'Erro de Conexão',
        errorMessage,
        backgroundColor: ConsColors.red,
        colorText: ConsColors.white,
        duration: const Duration(seconds: 5),
      );
    } finally {
      isLoading.value = false;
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
      isLoading.value = true;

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

      final response = await _authService.register(request);

      user.value = response.user;
      isLoggedIn.value = true;

      Get.snackbar(
        'Sucesso',
        'Cadastro realizado com sucesso!',
        backgroundColor: ConsColors.success,
        colorText: ConsColors.white,
      );

      // Navegar para a tela principal
      Get.offAllNamed(NavigationMenu.route);
    } catch (e) {
      Get.snackbar(
        'Erro',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: ConsColors.red,
        colorText: ConsColors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      isLoading.value = true;
      await _authService.logout();

      user.value = null;
      isLoggedIn.value = false;

      Get.snackbar(
        'Sucesso',
        'Logout realizado com sucesso!',
        backgroundColor: ConsColors.success,
        colorText: ConsColors.white,
      );

      // Navegar para a tela de login
      Get.offAllNamed(LoginScreen.route);
    } catch (e) {
      Get.snackbar(
        'Erro',
        'Erro ao fazer logout: ${e.toString()}',
        backgroundColor: ConsColors.red,
        colorText: ConsColors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Refresh Token (Mock - não implementado)
  Future<void> refreshToken() async {
    // Mock service não precisa refresh
  }

  // Obter dados atualizados do usuário (Mock)
  Future<void> getMe() async {
    // Mock service usa dados locais
    user.value = _authService.getCurrentUser();
  }

  // Converter cliente em prestador
  Future<void> becomeProvider() async {
    try {
      isLoading.value = true;
      
      if (user.value != null && user.value!.tipo == 'cliente') {
        // Simular conversão para prestador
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
        
        Get.snackbar(
          'Sucesso',
          'Agora você é um prestador de serviços!',
          backgroundColor: ConsColors.success,
          colorText: ConsColors.white,
        );
        
        // Voltar para tela principal
        Get.offAllNamed(NavigationMenu.route);
      }
    } catch (e) {
      Get.snackbar(
        'Erro',
        'Erro ao converter conta: ${e.toString()}',
        backgroundColor: ConsColors.red,
        colorText: ConsColors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Converter prestador em cliente
  Future<void> becomeClient() async {
    try {
      isLoading.value = true;
      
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
        
        Get.snackbar(
          'Sucesso',
          'Agora você é um cliente!',
          backgroundColor: ConsColors.success,
          colorText: ConsColors.white,
        );
        
        Get.offAllNamed(NavigationMenu.route);
      }
    } catch (e) {
      Get.snackbar(
        'Erro',
        'Erro ao converter conta: ${e.toString()}',
        backgroundColor: ConsColors.red,
        colorText: ConsColors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}