import 'package:front_end/utils/helpers/app_logger_helper.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../../utils/constants/api_constants.dart';

class WebSocketService {
  IO.Socket? _socket;
  final String baseUrl = ApiConstants.baseUrl.replaceAll('/api/v1', '');
  String? _currentToken;

  void connect(String token) {
    _currentToken = token;
    _socket = IO.io(baseUrl, <String, dynamic>{
      'transports': ['websocket'],
      'auth': {'token': token},
      'autoConnect': false,
    });

    _socket!.onConnect((_) {
      AppLogger.i('WebSocket conectado');
    });

    _socket!.onDisconnect((_) {
      AppLogger.w('WebSocket desconectado');
    });

    _socket!.onConnectError((error) {
      AppLogger.e('Erro de conexão WebSocket', error);
    });

    _socket!.onError((error) {
      AppLogger.e('Erro WebSocket', error);
    });

    _socket!.connect();
  }

  void joinService(int serviceId) {
    _socket?.emit('join', {'service_id': serviceId});
  }

  void sendMessage(int serviceId, String message, {int? destinatarioId}) {
    _socket?.emit('message', {
      'service_id': serviceId,
      'texto': message,
      if (destinatarioId != null) 'destinatario_id': destinatarioId,
    });
  }

  void onMessage(Function(dynamic) callback) {
    _socket?.on('message', callback);
  }

  void onTyping(Function(dynamic) callback) {
    _socket?.on('typing', callback);
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
  }
}
