/// Um produto que pode virar brinde: linha da função
/// "brindes_disponiveis(cliente, local)".
class BrindeDisponivel {
  final int idProduto;
  final String nome;

  /// Custo em pontos de cada unidade.
  final int pontos;

  /// Estoque no local escolhido.
  final int estoque;

  const BrindeDisponivel({
    required this.idProduto,
    required this.nome,
    required this.pontos,
    required this.estoque,
  });

  factory BrindeDisponivel.fromMap(Map<String, dynamic> m) => BrindeDisponivel(
        idProduto: (m['id_produto'] as num).toInt(),
        nome: m['nome'] as String,
        pontos: (m['pontos_resgate'] as num).toInt(),
        estoque: (m['estoque'] as num?)?.toInt() ?? 0,
      );

  bool get temEstoque => estoque > 0;
}
