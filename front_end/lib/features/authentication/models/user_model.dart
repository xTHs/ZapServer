class UserModel {
  final int id;
  final String nome;
  final String email;
  final String? telefone;
  final String tipo;
  final double? latitude;
  final double? longitude;
  final int raioKm;
  final bool ativo;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.nome,
    required this.email,
    this.telefone,
    required this.tipo,
    this.latitude,
    this.longitude,
    required this.raioKm,
    required this.ativo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      nome: json['nome'],
      email: json['email'],
      telefone: json['telefone'],
      tipo: json['tipo'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      raioKm: json['raioKm'] ?? json['raio_km'] ?? 10,
      ativo: json['ativo'] ?? true,
      createdAt: DateTime.parse(json['createdAt'] ?? json['created_at']),
      updatedAt: DateTime.parse(json['updatedAt'] ?? json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'telefone': telefone,
      'tipo': tipo,
      'latitude': latitude,
      'longitude': longitude,
      'raioKm': raioKm,
      'ativo': ativo,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
