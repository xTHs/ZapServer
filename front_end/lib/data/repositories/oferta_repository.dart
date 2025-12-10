import '../../core/network/api_client.dart';
import '../../features/services/models/oferta_model.dart';

abstract class IOfertaRepository {
  Future<void> createOferta({
    required int servicoId,
    required double precoInicial,
    String? descricao,
  });
  Future<void> acceptOferta(int ofertaId);
  Future<void> sendFinalPrice(int ofertaId, double precoFinal);
  Future<void> acceptFinalPrice(int ofertaId);
  Future<List<OfertaModel>> getOfertasByService(int servicoId);
}

class OfertaRepository implements IOfertaRepository {
  final ApiClient _apiClient = ApiClient();

  @override
  Future<void> createOferta({
    required int servicoId,
    required double precoInicial,
    String? descricao,
  }) async {
    print('DEBUG: Repository - Criando oferta para serviço $servicoId');
    try {
      final response = await _apiClient.post(
        '/ofertas',
        body: {
          'servicoId': servicoId,
          'precoInicial': precoInicial,
          if (descricao != null) 'descricao': descricao,
        },
        requiresAuth: true,
      );
      print('DEBUG: Repository - Oferta criada: $response');
    } catch (e) {
      print('DEBUG: Repository - Erro ao criar oferta: $e');
      rethrow;
    }
  }

  @override
  Future<void> acceptOferta(int ofertaId) async {
    print('DEBUG: Repository - Aceitando oferta $ofertaId');
    try {
      final response = await _apiClient.post(
        '/ofertas/$ofertaId/accept',
        requiresAuth: true,
      );
      print('DEBUG: Repository - Oferta aceita: $response');
    } catch (e) {
      print('DEBUG: Repository - Erro ao aceitar oferta: $e');
      rethrow;
    }
  }

  @override
  Future<void> sendFinalPrice(int ofertaId, double precoFinal) async {
    print('DEBUG: Repository - Enviando preço final $precoFinal para oferta $ofertaId');
    try {
      final response = await _apiClient.post(
        '/ofertas/$ofertaId/final-price',
        body: {'precoFinal': precoFinal},
        requiresAuth: true,
      );
      print('DEBUG: Repository - Preço final enviado: $response');
    } catch (e) {
      print('DEBUG: Repository - Erro ao enviar preço final: $e');
      rethrow;
    }
  }

  @override
  Future<void> acceptFinalPrice(int ofertaId) async {
    print('DEBUG: Repository - Aceitando preço final da oferta $ofertaId');
    try {
      final response = await _apiClient.post(
        '/ofertas/$ofertaId/accept-final',
        requiresAuth: true,
      );
      print('DEBUG: Repository - Preço final aceito: $response');
    } catch (e) {
      print('DEBUG: Repository - Erro ao aceitar preço final: $e');
      rethrow;
    }
  }

  @override
  Future<List<OfertaModel>> getOfertasByService(int servicoId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/ofertas/service/$servicoId',
      requiresAuth: true,
    );

    final List<dynamic> data = response['data'] ?? [];
    return data.map((json) => OfertaModel.fromJson(json)).toList();
  }
}