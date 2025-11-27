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
  final RxString welcomeMessage = 'Bem-vindo ao ZapServer!'.obs;

  @override
  void onInit() {
    super.onInit();
    loadHomeData();
  }

  // Carregar dados da home
  Future<void> loadHomeData() async {
    // Carregar em paralelo sem bloquear
    loadCategories();
    loadFeaturedServices();
    loadLandingData();
  }

  // Carregar categorias
  Future<void> loadCategories() async {
    try {
      print('🔵 Iniciando loadCategories...');
      final categoriesData = await _publicService.getCategories();
      print('🔵 Dados recebidos: ${categoriesData.length} categorias');
      print('🔵 Primeira categoria: ${categoriesData.isNotEmpty ? categoriesData[0] : "vazio"}');
      categories.value = categoriesData
          .map((json) => CategoryModel.fromJson(json))
          .toList();
      print('✅ ${categories.length} categorias carregadas!');
    } catch (e, stack) {
      print('❌ Erro categorias: $e');
      print('❌ Stack: $stack');
      categories.value = [];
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

  // Buscar serviços por categoria
  void searchByCategory(int categoryId) {
    // Navegar para página de busca com filtro de categoria
    Get.toNamed('/search', arguments: {'categoria_id': categoryId});
  }
}