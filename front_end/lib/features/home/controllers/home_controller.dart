import 'package:get/get.dart';
import '../../../core/base/base_controller.dart';
import '../../../data/services/public_service.dart';
import '../../services/models/category_model.dart';
import '../../services/models/service_model.dart';

class HomeController extends BaseController {
  static HomeController get instance => Get.find();

  final PublicService _publicService = Get.find<PublicService>();

  // Observables
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<ServiceModel> featuredServices = <ServiceModel>[].obs;
  final RxList<ServiceModel> userHistory = <ServiceModel>[].obs;
  final RxString welcomeMessage = 'Bem-vindo ao ZapServer!'.obs;

  @override
  void onInit() {
    super.onInit();
    loadHomeData();
  }

  // Carregar dados da home
  Future<void> loadHomeData() async {
    await withLoading(() async {
      await Future.wait([
        loadCategories(),
        loadFeaturedServices(),
        loadUserHistory(),
        loadLandingData(),
      ]);
    }).catchError((e) {
      handleError(e, 'Erro ao carregar dados da home');
      return null;
    });
  }

  // Carregar categorias
  Future<void> loadCategories() async {
    try {
      final categoriesData = await _publicService.getCategories();
      categories.value = categoriesData
          .map((json) => CategoryModel.fromJson(json))
          .toList();
    } catch (e) {
      // Usar categorias padrão em caso de erro
      categories.value = [
        CategoryModel(
          id: 1,
          nome: 'Limpeza',
          icone: 'cleaning_services',
          ativo: true,
          createdAt: DateTime.now(),
        ),
        CategoryModel(
          id: 2,
          nome: 'Elétrica',
          icone: 'electrical_services',
          ativo: true,
          createdAt: DateTime.now(),
        ),
        CategoryModel(
          id: 3,
          nome: 'Encanamento',
          icone: 'plumbing',
          ativo: true,
          createdAt: DateTime.now(),
        ),
        CategoryModel(
          id: 4,
          nome: 'Jardinagem',
          icone: 'grass',
          ativo: true,
          createdAt: DateTime.now(),
        ),
      ];
    }
  }

  // Carregar serviços em destaque
  Future<void> loadFeaturedServices() async {
    try {
      final servicesData = await _publicService.getCarouselServices();
      featuredServices.value = servicesData
          .map((json) => ServiceModel.fromJson(json))
          .toList();
    } catch (e) {
      // Em caso de erro, manter lista vazia
      featuredServices.value = [];
    }
  }

  // Carregar dados da landing
  Future<void> loadLandingData() async {
    try {
      final landingData = await _publicService.getLandingData();
      welcomeMessage.value = landingData['subtitle'] ?? 'Bem-vindo ao ZapServer!';
    } catch (e) {
      // Manter mensagem padrão
    }
  }

  // Carregar histórico do usuário
  Future<void> loadUserHistory() async {
    try {
      // TODO: Implementar endpoint de histórico no backend
      // Por enquanto, manter lista vazia
      userHistory.value = [];
    } catch (e) {
      userHistory.value = [];
    }
  }

  // Buscar serviços por categoria
  void searchByCategory(int categoryId) {
    // Navegar para página de busca com filtro de categoria
    Get.toNamed('/search', arguments: {'categoria_id': categoryId});
  }
}