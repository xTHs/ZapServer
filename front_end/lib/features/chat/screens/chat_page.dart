import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/design_system/design_system.dart';
import '../controllers/chat_controller.dart';
import '../../authentication/controllers/auth_controller.dart';

class ChatPage extends StatefulWidget {
  final int serviceId;
  final String serviceTitle;
  final String? serviceStatus;

  const ChatPage({
    super.key,
    required this.serviceId,
    required this.serviceTitle,
    this.serviceStatus,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final controller = Get.find<ChatController>();
    controller.joinService(widget.serviceId);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool get _isClosed => widget.serviceStatus == 'completed' || widget.serviceStatus == 'cancelled';

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ChatController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? ZapColors.darkBackground : ZapColors.lightBackground;

    return Scaffold(
      appBar: ZapAppBar(
        title: widget.serviceTitle,
        actions: [
          Obx(() => controller.isConnected.value
              ? const Icon(Icons.circle, color: ZapColors.success, size: 12)
              : const Icon(Icons.circle, color: ZapColors.error, size: 12)),
          const SizedBox(width: ZapSpacing.m),
        ],
      ),
      body: Column(
        children: [
          if (_isClosed)
            Container(
              padding: EdgeInsets.all(ZapSpacing.m),
              color: Colors.orange[100],
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.orange[800]),
                  SizedBox(width: ZapSpacing.m),
                  Expanded(
                    child: Text(
                      'Este pedido foi finalizado. Não é possível enviar mensagens.',
                      style: ZapTypography.bodySmall.copyWith(color: Colors.orange[800]),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading && controller.messages.isEmpty) {
                return const ZapLoading();
              }

              if (controller.messages.isEmpty) {
                return ZapEmptyState(
                  icon: Icons.chat_bubble_outline,
                  title: 'Nenhuma mensagem',
                  subtitle: 'Inicie a conversa enviando uma mensagem',
                );
              }

              return ListView.builder(
                controller: _scrollController,
                reverse: true,
                padding: EdgeInsets.all(ZapSpacing.m),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final message = controller.messages[index];
                  final authController = Get.find<AuthController>();
                  final currentUserId = authController.user.value?.id ?? 0;
                  final isMe = message.remetenteId == currentUserId;

                  return _MessageBubble(
                    message: message.texto,
                    isMe: isMe,
                    time: _formatTime(message.createdAt),
                    isDark: isDark,
                  );
                },
              );
            }),
          ),
          Obx(() => controller.isTyping.value
              ? Padding(
                  padding: EdgeInsets.all(ZapSpacing.s),
                  child: Row(
                    children: [
                      SizedBox(width: ZapSpacing.m),
                      Text('Digitando...', style: ZapTypography.bodySmall),
                    ],
                  ),
                )
              : const SizedBox.shrink()),
          if (!_isClosed)
            Container(
              padding: EdgeInsets.all(ZapSpacing.m),
              decoration: BoxDecoration(
                color: bgColor,
                border: Border(
                  top: BorderSide(
                    color: isDark ? ZapColors.darkBorder : ZapColors.lightBorder,
                  ),
                ),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Digite uma mensagem...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(ZapRadius.l),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: ZapSpacing.m,
                            vertical: ZapSpacing.s,
                          ),
                        ),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(controller),
                      ),
                    ),
                    SizedBox(width: ZapSpacing.s),
                    FloatingActionButton(
                      mini: true,
                      onPressed: () => _sendMessage(controller),
                      child: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _sendMessage(ChatController controller) {
    final text = _messageController.text.trim();
    if (text.isNotEmpty && !_isClosed) {
      controller.sendMessage(text);
      _messageController.clear();
    }
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _MessageBubble extends StatelessWidget {
  final String message;
  final bool isMe;
  final String time;
  final bool isDark;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.time,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: ZapSpacing.s),
        padding: EdgeInsets.all(ZapSpacing.m),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        decoration: BoxDecoration(
          color: isMe
              ? ZapColors.yellow
              : (isDark ? ZapColors.darkSurfaceElevated : ZapColors.lightSurface),
          borderRadius: BorderRadius.circular(ZapRadius.m),
          border: !isMe && !isDark ? Border.all(color: ZapColors.lightBorder) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: ZapTypography.bodyMedium.copyWith(
                color: isMe ? ZapColors.black : (isDark ? ZapColors.darkTextPrimary : ZapColors.lightTextPrimary),
              ),
            ),
            SizedBox(height: ZapSpacing.xs),
            Text(
              time,
              style: ZapTypography.bodySmall.copyWith(
                color: isMe
                    ? ZapColors.black.withOpacity(0.6)
                    : (isDark ? ZapColors.darkTextTertiary : ZapColors.lightTextTertiary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
