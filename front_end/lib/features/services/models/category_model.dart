class CategoryModel {
  final int id;
  final String nome;
  final String? descricao;
  final String? icone;
  final bool ativo;
  final DateTime createdAt;

  CategoryModel({
    required this.id,
    required this.nome,
    this.descricao,
    this.icone,
    required this.ativo,
    required this.createdAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      nome: json['nome'],
      descricao: json['descricao'],
      icone: json['icone'],
      ativo: json['ativo'] ?? true,
      createdAt: DateTime.parse(json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'descricao': descricao,
      'icone': icone,
      'ativo': ativo,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
