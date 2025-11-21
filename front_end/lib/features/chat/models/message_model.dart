class Message {
  final int id;
  final String texto;
  final String tipo;
  final DateTime createdAt;
  final int remetenteId;
  final int destinatarioId;
  final MessageSender? remetente;
  final bool isRead;

  Message({
    required this.id,
    required this.texto,
    required this.tipo,
    required this.createdAt,
    required this.remetenteId,
    required this.destinatarioId,
    this.remetente,
    this.isRead = false,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      texto: json['texto'],
      tipo: json['tipo'] ?? 'text',
      createdAt: DateTime.parse(json['createdAt']),
      remetenteId: json['remetenteId'],
      destinatarioId: json['destinatarioId'],
      remetente: json['remetente'] != null 
          ? MessageSender.fromJson(json['remetente']) 
          : null,
      isRead: json['isRead'] ?? false,
    );
  }

  bool isMine(int currentUserId) => remetenteId == currentUserId;
}

class MessageSender {
  final int id;
  final String nome;
  final String? avatar;

  MessageSender({
    required this.id,
    required this.nome,
    this.avatar,
  });

  factory MessageSender.fromJson(Map<String, dynamic> json) {
    return MessageSender(
      id: json['id'],
      nome: json['nome'],
      avatar: json['avatar'],
    );
  }
}
