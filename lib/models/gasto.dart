class Gasto {
  int? id;
  String nome;
  double valor;
  String categoria;

  Gasto({
    this.id,
    required this.nome,
    required this.valor,
    required this.categoria,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'nome': nome, 'valor': valor, 'categoria': categoria};
  }

  factory Gasto.fromMap(Map<String, dynamic> map) {
    return Gasto(
      id: map['id'],
      nome: map['nome'],
      valor: (map['valor'] as num).toDouble(),
      categoria: map['categoria'],
    );
  }
}
