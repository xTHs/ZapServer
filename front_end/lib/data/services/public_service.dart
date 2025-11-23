import 'package:get/get.dart';
import '../../core/network/api_client.dart';

class PublicService {
  ApiClient get _apiClient => Get.find<ApiClient>();

  // Obter dados da landing page
  Future<Map<String, dynamic>> getLandingData() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/public/landing',
        requiresAuth: false,
      );
      return response;
    } catch (e) {
      return {
        'title': 'ZapServer',
        'subtitle': 'Conectando você aos melhores prestadores de serviços',
        'categories': [],
      };
    }
  }

  // Obter serviços em destaque para o carousel
  Future<List<Map<String, dynamic>>> getCarouselServices() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/public/services/carousel',
        requiresAuth: false,
      );
      
      final List<dynamic> services = response['services'] ?? [];
      return services.cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  // Obter categorias disponíveis
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/public/categories',
        requiresAuth: false,
      );
      
      final List<dynamic> categories = response['data'] ?? [];
      return categories.cast<Map<String, dynamic>>();
    } catch (e) {
      // Retornar categorias padrão se a API não estiver disponível
      return [
        {'id': 1, 'nome': 'Limpeza', 'icone': 'cleaning_services', 'ativo': true},
        {'id': 2, 'nome': 'Elétrica', 'icone': 'electrical_services', 'ativo': true},
        {'id': 3, 'nome': 'Encanamento', 'icone': 'plumbing', 'ativo': true},
        {'id': 4, 'nome': 'Jardinagem', 'icone': 'grass', 'ativo': true},
        {'id': 5, 'nome': 'Pintura', 'icone': 'format_paint', 'ativo': true},
        {'id': 6, 'nome': 'Montagem', 'icone': 'build', 'ativo': true},
      ];
    }
  }
}