/// Origem do produto: decide de onde vem o custo e o tipo de entrada.
/// - fabricado: custo vem da estrutura de custo (ficha técnica);
///   entrada de estoque = Produção (sem preço).
/// - comprado: custo médio ponderado das compras;
///   entrada de estoque = Compra (com custo unitário).
enum OrigemProduto {
  fabricado('fabricado', 'Produção própria'),
  comprado('comprado', 'Revenda');

  final String valorBanco;
  final String titulo;
  const OrigemProduto(this.valorBanco, this.titulo);

  static OrigemProduto deBanco(String? valor) =>
      valor == 'comprado' ? comprado : fabricado;
}

/// Unidades da medida do produto, na ordem do dropdown.
abstract class UnidadeMedida {
  static const todas = ['mg', 'g', 'kg', 'ml', 'L', 'mm', 'cm', 'm', 'un'];
}

class Produto {
  final int id;
  final String nome;

  /// Texto livre (ingredientes, material, detalhes). Opcional.
  final String? descricao;

  /// Medida informativa: "25 g", "200 ml", "12 un". Os dois juntos ou nenhum.
  final double? medidaValor;
  final String? medidaUnidade;

  /// SKU ou código de barras. Único dentro da empresa. Opcional.
  final String? codigo;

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
    this.descricao,
    this.medidaValor,
    this.medidaUnidade,
    this.codigo,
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
      descricao: json['descricao'] as String?,
      medidaValor: (json['medida_valor'] as num?)?.toDouble(),
      medidaUnidade: json['medida_unidade'] as String?,
      codigo: json['codigo'] as String?,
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

  /// Nome exibido nas telas. Antes era "nome + sabor"; o sabor foi
  /// juntado ao nome no banco (02/01/2027), então agora é só o nome.
  /// Mantido para não mudar as telas que já usam.
  String get nomeCompleto => nome;

  /// "25 g", "1,5 L", "12 un" (nulo sem medida).
  String? get medidaTexto {
    final v = medidaValor;
    final u = medidaUnidade;
    if (v == null || u == null) return null;
    final numero = v == v.roundToDouble()
        ? v.toInt().toString()
        : v.toString().replaceAll('.', ',');
    return '$numero $u';
  }

  Produto copiarComEstoque({
    required int estoqueGeral,
    required int estoqueCasa,
    required int estoqueRua,
  }) {
    return Produto(
      id: id,
      nome: nome,
      descricao: descricao,
      medidaValor: medidaValor,
      medidaUnidade: medidaUnidade,
      codigo: codigo,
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
