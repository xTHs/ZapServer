import '../../core/network/api_client.dart';

class PublicService {
  final ApiClient _apiClient = ApiClient();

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
      
      final List<dynamic> services = response['data'] ?? [];
      return services.cast<Map<String, dynamic>>();
    } catch (e) {
      print('🔴 Erro ao carregar carousel: $e');
      return [];
    }
  }

  // Obter categorias disponíveis
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      print('🌐 Chamando API: /public/categories');
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/public/categories',
        requiresAuth: false,
      );
      print('🌐 Resposta completa: $response');
      print('🌐 Tipo da resposta: ${response.runtimeType}');
      
      final List<dynamic> categories = response['data'] ?? [];
      print('🌐 Categorias extraídas: ${categories.length}');
      return categories.cast<Map<String, dynamic>>();
    } catch (e, stack) {
      print('🔴 Erro na API de categorias: $e');
      print('🔴 Stack: $stack');
      rethrow;
    }
  }
}