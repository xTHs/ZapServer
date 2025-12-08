class ServiceModel {
  final int id;
  final int clienteId;
  final int? prestadorId;
  final int categoriaId;
  final String titulo;
  final String? descricao;
  final double? precoEstimado;
  final String? enderecoTexto;
  final double? latitude;
  final double? longitude;
  final DateTime? horarioPrevisto;
  final String status;
  final bool clienteConcluiu;
  final bool prestadorConcluiu;
  final String? canceladoPor;
  final String? motivoCancelamento;
  final DateTime? clienteConcluiuEm;
  final DateTime? prestadorConcluiuEm;
  final DateTime? canceladoEm;
  final DateTime postedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  ServiceModel({
    required this.id,
    required this.clienteId,
    this.prestadorId,
    required this.categoriaId,
    required this.titulo,
    this.descricao,
    this.precoEstimado,
    this.enderecoTexto,
    this.latitude,
    this.longitude,
    this.horarioPrevisto,
    required this.status,
    this.clienteConcluiu = false,
    this.prestadorConcluiu = false,
    this.canceladoPor,
    this.motivoCancelamento,
    this.clienteConcluiuEm,
    this.prestadorConcluiuEm,
    this.canceladoEm,
    required this.postedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    try {
      return ServiceModel(
        id: json['id'] as int,
        clienteId: (json['clienteId'] ?? json['cliente_id']) as int,
        prestadorId: json['prestadorId'] ?? json['prestador_id'],
        categoriaId: (json['categoriaId'] ?? json['categoria_id']) as int,
        titulo: json['titulo'] as String,
        descricao: json['descricao'] as String?,
        precoEstimado: (json['precoEstimado'] ?? json['preco_estimado'])?.toDouble(),
        enderecoTexto: json['enderecoTexto'] ?? json['endereco_texto'],
        latitude: json['latitude']?.toDouble(),
        longitude: json['longitude']?.toDouble(),
        horarioPrevisto: json['horarioPrevisto'] != null
            ? DateTime.parse(json['horarioPrevisto'])
            : json['horario_previsto'] != null
            ? DateTime.parse(json['horario_previsto'])
            : null,
        status: json['status'] as String? ?? 'pendente',
        clienteConcluiu: json['clienteConcluiu'] ?? json['cliente_concluiu'] ?? false,
        prestadorConcluiu: json['prestadorConcluiu'] ?? json['prestador_concluiu'] ?? false,
        canceladoPor: json['canceladoPor'] ?? json['cancelado_por'],
        motivoCancelamento: json['motivoCancelamento'] ?? json['motivo_cancelamento'],
        clienteConcluiuEm: json['clienteConcluiuEm'] != null
            ? DateTime.parse(json['clienteConcluiuEm'])
            : json['cliente_concluiu_em'] != null
            ? DateTime.parse(json['cliente_concluiu_em'])
            : null,
        prestadorConcluiuEm: json['prestadorConcluiuEm'] != null
            ? DateTime.parse(json['prestadorConcluiuEm'])
            : json['prestador_concluiu_em'] != null
            ? DateTime.parse(json['prestador_concluiu_em'])
            : null,
        canceladoEm: json['canceladoEm'] != null
            ? DateTime.parse(json['canceladoEm'])
            : json['cancelado_em'] != null
            ? DateTime.parse(json['cancelado_em'])
            : null,
        postedAt: DateTime.parse(json['postedAt'] ?? json['posted_at'] ?? DateTime.now().toIso8601String()),
        createdAt: DateTime.parse(json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String()),
        updatedAt: DateTime.parse(json['updatedAt'] ?? json['updated_at'] ?? DateTime.now().toIso8601String()),
      );
    } catch (e) {
      print('Erro ao parsear ServiceModel: $e');
      print('JSON recebido: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cliente_id': clienteId,
      'prestador_id': prestadorId,
      'categoria_id': categoriaId,
      'titulo': titulo,
      'descricao': descricao,
      'preco_estimado': precoEstimado,
      'endereco_texto': enderecoTexto,
      'latitude': latitude,
      'longitude': longitude,
      'horario_previsto': horarioPrevisto?.toIso8601String(),
      'status': status,
      'cliente_concluiu': clienteConcluiu,
      'prestador_concluiu': prestadorConcluiu,
      'cancelado_por': canceladoPor,
      'motivo_cancelamento': motivoCancelamento,
      'cliente_concluiu_em': clienteConcluiuEm?.toIso8601String(),
      'prestador_concluiu_em': prestadorConcluiuEm?.toIso8601String(),
      'cancelado_em': canceladoEm?.toIso8601String(),
      'posted_at': postedAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String getStatusLabel() {
    switch (status) {
      case 'open':
        return 'Aberto';
      case 'assigned':
        return 'Atribuído';
      case 'in_progress':
        if (clienteConcluiu && prestadorConcluiu) return 'Concluído';
        if (clienteConcluiu) return 'Aguardando conclusão do prestador';
        if (prestadorConcluiu) return 'Aguardando conclusão do cliente';
        return 'Em andamento';
      case 'completed':
        return 'Concluído';
      case 'cancelled':
        return 'Cancelado';
      default:
        return status;
    }
  }

  bool canComplete(String userType) {
    if (status != 'in_progress') return false;
    if (userType == 'cliente') return !clienteConcluiu;
    if (userType == 'prestador') return !prestadorConcluiu;
    return false;
  }

  bool canCancel() {
    return status != 'completed' && status != 'cancelled';
  }
}
