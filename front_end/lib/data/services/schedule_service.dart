import 'package:front_end/core/network/api_client.dart';

class ScheduleService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Map<String, dynamic>>> checkAvailability({
    required int servicoId,
    required String data,
    required Map<String, String> janela,
  }) async {
    final response = await _apiClient.post(
      '/schedule/availability',
      body: {
        'servico_id': servicoId,
        'data': data,
        'janela': janela,
      },
      requiresAuth: true,
    );

    return List<Map<String, dynamic>>.from(response['slots'] ?? []);
  }

  Future<Map<String, dynamic>> bookService({
    required int servicoId,
    required int prestadorId,
    required String horarioPrevisto,
  }) async {
    return await _apiClient.post(
      '/schedule/book',
      body: {
        'servico_id': servicoId,
        'prestador_id': prestadorId,
        'horario_previsto': horarioPrevisto,
      },
    );
  }
}
