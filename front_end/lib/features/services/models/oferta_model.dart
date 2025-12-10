class OfertaModel {
  final int id;
  final int servicoId;
  final int prestadorId;
  final String? prestadorNome;
  final double precoInicial;
  final double? precoFinal;
  final String? descricao;
  final String status;
  final DateTime? aceitaEm;
  final DateTime? precoFinalEnviadoEm;
  final DateTime createdAt;

  OfertaModel({
    required this.id,
    required this.servicoId,
    required this.prestadorId,
    this.prestadorNome,
    required this.precoInicial,
    this.precoFinal,
    this.descricao,
    required this.status,
    this.aceitaEm,
    this.precoFinalEnviadoEm,
    required this.createdAt,
  });

  factory OfertaModel.fromJson(Map<String, dynamic> json) {
    return OfertaModel(
      id: json['id'],
      servicoId: json['servicoId'],
      prestadorId: json['prestadorId'],
      prestadorNome: json['prestador']?['nome'],
      precoInicial: double.parse(json['precoInicial'].toString()),
      precoFinal: json['precoFinal'] != null ? double.parse(json['precoFinal'].toString()) : null,
      descricao: json['descricao'],
      status: json['status'],
      aceitaEm: json['aceitaEm'] != null ? DateTime.parse(json['aceitaEm']) : null,
      precoFinalEnviadoEm: json['precoFinalEnviadoEm'] != null ? DateTime.parse(json['precoFinalEnviadoEm']) : null,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'servicoId': servicoId,
      'prestadorId': prestadorId,
      'precoInicial': precoInicial,
      'precoFinal': precoFinal,
      'descricao': descricao,
      'status': status,
      'aceitaEm': aceitaEm?.toIso8601String(),
      'precoFinalEnviadoEm': precoFinalEnviadoEm?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String get statusText {
    switch (status) {
      case 'pending':
        return 'Aguardando';
      case 'accepted':
        return 'Aceita';
      case 'rejected':
        return 'Rejeitada';
      case 'final_price_sent':
        return 'Preço Final Enviado';
      case 'completed':
        return 'Concluída';
      default:
        return status;
    }
  }
}