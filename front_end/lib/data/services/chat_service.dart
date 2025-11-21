import 'package:front_end/core/network/api_client.dart';

class ChatService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> getMessages(
    int serviceId, {
    String? cursor,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{
      'limit': limit.toString(),
      if (cursor != null) 'cursor': cursor,
    };

    return await _apiClient.get(
      '/messages/$serviceId',
      queryParams: queryParams,
    );
  }
}
