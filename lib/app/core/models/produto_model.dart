/// Origem do produto: decide de onde vem o custo e o tipo de entrada.
/// - fabricado: custo vem da estrutura de custo (ficha técnica);
///   entrada de estoque = Produção (sem preço).
/// - comprado: custo médio ponderado das compras;
///   entrada de estoque = Compra (com custo unitário).
enum OrigemProduto {
  fabricado('fabricado', 'Fabricado'),
  comprado('comprado', 'Comprado');

  final String valorBanco;
  final String titulo;
  const OrigemProduto(this.valorBanco, this.titulo);

  static OrigemProduto deBanco(String? valor) =>
      valor == 'comprado' ? comprado : fabricado;
}

class Produto {
  final int id;
  final String nome;
  final String? sabor;
  final double? pesoG;
  final double preco;

  /// Meta do brinde (pontos para trocar por este produto). Nulo = não vale
  /// como brinde.
  final int? pontosResgate;

  /// Pontos que cada unidade dá. Nulo = padrão do negócio; 0 = não pontua.
  final int? pontosGanhos;

  final String? imagemUrl;
  final int? idCategoria;
  final String? categoriaNome;

  final OrigemProduto origem;

  /// Custo calculado (estrutura de custo ou custo médio das compras).
  /// Só leitura no app.
  final double? custo;
  final bool ativo;

  final int estoqueGeral;
  final int estoqueCasa;
  final int estoqueRua;

  Produto({
    required this.id,
    required this.nome,
    this.sabor,
    this.pesoG,
    required this.preco,
    this.pontosResgate,
    this.pontosGanhos,
    this.imagemUrl,
    this.idCategoria,
    this.categoriaNome,
    this.origem = OrigemProduto.fabricado,
    this.custo,
    this.ativo = true,
    this.estoqueGeral = 0,
    this.estoqueCasa = 0,
    this.estoqueRua = 0,
  });

  factory Produto.fromJson(Map<String, dynamic> json) {
    return Produto(
      id: json['id'] as int,
      nome: json['nome'] as String,
      sabor: json['sabor'] as String?,
      pesoG: (json['peso_g'] as num?)?.toDouble(),
      preco: (json['preco'] as num).toDouble(),
      pontosResgate: json['pontos_resgate'] as int?,
      pontosGanhos: json['pontos_ganhos'] as int?,
      imagemUrl: json['imagem_url'] as String?,
      idCategoria: json['id_categoria'] as int?,
      categoriaNome:
          (json['categoria'] as Map<String, dynamic>?)?['nome'] as String?,
      origem: OrigemProduto.deBanco(json['origem'] as String?),
      custo: (json['custo'] as num?)?.toDouble(),
      ativo: json['ativo'] as bool? ?? true,
    );
  }

  /// "Trufa Maracujá" (nome + sabor).
  String get nomeCompleto {
    final s = sabor?.trim();
    return (s == null || s.isEmpty) ? nome : '$nome $s';
  }

  Produto copiarComEstoque({
    required int estoqueGeral,
    required int estoqueCasa,
    required int estoqueRua,
  }) {
    return Produto(
      id: id,
      nome: nome,
      sabor: sabor,
      pesoG: pesoG,
      preco: preco,
      pontosResgate: pontosResgate,
      pontosGanhos: pontosGanhos,
      imagemUrl: imagemUrl,
      idCategoria: idCategoria,
      categoriaNome: categoriaNome,
      origem: origem,
      custo: custo,
      ativo: ativo,
      estoqueGeral: estoqueGeral,
      estoqueCasa: estoqueCasa,
      estoqueRua: estoqueRua,
    );
  }
}
