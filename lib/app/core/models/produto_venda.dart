/// De qual estoque a venda está saindo.
///
/// No banco, os locais são a tabela "ambiente":
///   estabelecimento = ambiente do tipo "casa"
///   mao             = ambiente do tipo "rua"
enum LocalEstoque { estabelecimento, mao }

class ProdutoVenda {
  final int id;
  final String nome;
  final String categoria;
  final double preco;
  final String? fotoUrl;

  /// Quantidade em cada local, ex.: {estabelecimento: 14, mao: 6}.
  final Map<LocalEstoque, int> estoque;

  const ProdutoVenda({
    required this.id,
    required this.nome,
    required this.categoria,
    required this.preco,
    required this.estoque,
    this.fotoUrl,
  });

  /// Quanto há deste produto no local informado.
  int disponivelEm(LocalEstoque local) => estoque[local] ?? 0;
}
