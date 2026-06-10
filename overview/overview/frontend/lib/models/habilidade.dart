class Habilidade {
  final int id;
  final String nome;
  final String descricao;
  final int heroId;

  Habilidade({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.heroId,
  });

  factory Habilidade.fromJson(Map<String, dynamic> json) {
    return Habilidade(
      id: json['id'],
      nome: json['nome'],
      descricao: json['descricao'],
      heroId: json['heroId'],
    );
  }
}
