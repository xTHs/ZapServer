import 'package:get/get.dart';
import 'package:front_end/core/base/base_controller.dart';
import 'package:front_end/data/services/chat_service.dart';
import 'package:front_end/data/services/websocket_service.dart';
import 'package:front_end/features/chat/models/message_model.dart';
import 'package:front_end/features/authentication/controllers/auth_controller.dart';
import 'package:get_storage/get_storage.dart';

class ChatController extends BaseController {
  final ChatService _chatService = ChatService();
  final WebSocketService _wsService = WebSocketService();
  final _storage = GetStorage();

  final RxList<Message> messages = <Message>[].obs;
  final RxBool isConnected = false.obs;
  final RxBool isTyping = false.obs;
  final Rx<String?> nextCursor = Rx<String?>(null);
  final RxBool hasMore = true.obs;

  int? currentServiceId;

  @override
  void onInit() {
    super.onInit();
    _connectWebSocket();
  }

  void _connectWebSocket() {
    final token = _storage.read('access_token');
    if (token != null) {
      _wsService.connect(token);
      isConnected.value = true;

      _wsService.onMessage((data) {
        final message = Message.fromJson(data);
        messages.insert(0, message);
      });

      _wsService.onTyping((data) {
        isTyping.value = data['isTyping'] ?? false;
      });
    }
  }

  Future<void> loadMessages(int serviceId, {bool loadMore = false}) async {
    if (!loadMore) {
      currentServiceId = serviceId;
      messages.clear();
      nextCursor.value = null;
      hasMore.value = true;
    }

    if (!hasMore.value) return;

    await withLoading(() async {
      final response = await _chatService.getMessages(
        serviceId,
        cursor: nextCursor.value ?? '',
      );

      final List<dynamic> messagesJson = response['data'] ?? [];
      final newMessages = messagesJson.map((m) => Message.fromJson(m)).toList();
      
      if (loadMore) {
        messages.addAll(newMessages);
      } else {
        messages.value = newMessages;
      }

      nextCursor.value = response['nextCursor'] as String?;
      hasMore.value = response['hasMore'] ?? false;
    });
  }

  void joinService(int serviceId) {
    currentServiceId = serviceId;
    _wsService.joinService(serviceId);
    loadMessages(serviceId);
  }

  void sendMessage(String text) {
    if (currentServiceId == null || text.trim().isEmpty) return;

    _wsService.sendMessage(currentServiceId!, text.trim());
  }

  @override
  void onClose() {
    _wsService.disconnect();
    super.onClose();
  }
}
