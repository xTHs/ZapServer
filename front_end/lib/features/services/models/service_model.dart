import 'package:front_end/utils/helpers/app_logger_helper.dart';

class Cliente {
  final int id;
  final String nome;
  Cliente({required this.id, required this.nome});
  factory Cliente.fromJson(Map<String, dynamic> json) => Cliente(id: json['id'], nome: json['nome']);
}

class Prestador {
  final int id;
  final String nome;
  Prestador({required this.id, required this.nome});
  factory Prestador.fromJson(Map<String, dynamic> json) => Prestador(id: json['id'], nome: json['nome']);
}

class ServiceModel {
  final int id;
  final int clienteId;
  final Cliente? cliente;
  final int? prestadorId;
  final Prestador? prestador;
  final int categoriaId;
  final String titulo;
  final String? descricao;
  final double? precoEstimado;
  final String? enderecoTexto;
  final double? latitude;
  final double? longitude;
  final DateTime? horarioPrevisto;
  final String status;
  final DateTime postedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  ServiceModel({
    required this.id,
    required this.clienteId,
    this.cliente,
    this.prestadorId,
    this.prestador,
    required this.categoriaId,
    required this.titulo,
    this.descricao,
    this.precoEstimado,
    this.enderecoTexto,
    this.latitude,
    this.longitude,
    this.horarioPrevisto,
    required this.status,
    required this.postedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    try {
      return ServiceModel(
        id: json['id'] as int,
        clienteId: (json['clienteId'] ?? json['cliente_id']) as int,
        cliente: json['cliente'] != null ? Cliente.fromJson(json['cliente']) : null,
        prestadorId: json['prestadorId'] ?? json['prestador_id'],
        prestador: json['prestador'] != null ? Prestador.fromJson(json['prestador']) : null,
        categoriaId: (json['categoriaId'] ?? json['categoria_id']) as int,
        titulo: json['titulo'] as String,
        descricao: json['descricao'] as String?,
        precoEstimado:
            (json['precoEstimado'] ?? json['preco_estimado'])?.toDouble(),
        enderecoTexto:
            json['enderecoTexto'] ?? json['endereco_texto'],
        latitude: json['latitude']?.toDouble(),
        longitude: json['longitude']?.toDouble(),
        horarioPrevisto: json['horarioPrevisto'] != null
            ? DateTime.parse(json['horarioPrevisto'])
            : json['horario_previsto'] != null
                ? DateTime.parse(json['horario_previsto'])
                : null,
        status: json['status'] as String? ?? 'pendente',
        postedAt: DateTime.parse(
          json['postedAt'] ??
              json['posted_at'] ??
              DateTime.now().toIso8601String(),
        ),
        createdAt: DateTime.parse(
          json['createdAt'] ??
              json['created_at'] ??
              DateTime.now().toIso8601String(),
        ),
        updatedAt: DateTime.parse(
          json['updatedAt'] ??
              json['updated_at'] ??
              DateTime.now().toIso8601String(),
        ),
      );
    } catch (e) {
      AppLogger.e('Erro ao parsear ServiceModel: $e');
      AppLogger.i('JSON recebido: $json');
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
      'posted_at': postedAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
