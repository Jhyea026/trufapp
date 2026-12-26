/// Saída aberta (função "saidas_abertas").
class SaidaAberta {
  final int id;
  final String idUsuario;
  final String pessoa;
  final DateTime abertaEm;
  final int itensNaMao;
  final bool minha;

  const SaidaAberta({
    required this.id,
    required this.idUsuario,
    required this.pessoa,
    required this.abertaEm,
    required this.itensNaMao,
    required this.minha,
  });

  factory SaidaAberta.fromMap(Map<String, dynamic> m) => SaidaAberta(
        id: (m['id'] as num).toInt(),
        idUsuario: m['id_usuario'] as String,
        pessoa: m['pessoa'] as String? ?? '',
        abertaEm: DateTime.parse(m['aberta_em'] as String).toLocal(),
        itensNaMao: (m['itens_na_mao'] as num?)?.toInt() ?? 0,
        minha: m['minha'] as bool? ?? false,
      );
}

/// Quantidades de um produto na saída (função "itens_saida").
class ItemSaida {
  final int idProduto;
  final String produto;
  final int levou;
  final int devolveu;
  final int vendeu;
  final int brinde;
  final int perda;
  final int naMao;

  const ItemSaida({
    required this.idProduto,
    required this.produto,
    required this.levou,
    required this.devolveu,
    required this.vendeu,
    required this.brinde,
    required this.perda,
    required this.naMao,
  });

  /// Levou menos o que já devolveu antes de fechar.
  int get levouLiquido => levou - devolveu;

  /// Vendas + brindes (o que saiu para clientes).
  int get saiu => vendeu + brinde;

  factory ItemSaida.fromMap(Map<String, dynamic> m) => ItemSaida(
        idProduto: (m['id_produto'] as num).toInt(),
        produto: m['produto'] as String? ?? '',
        levou: (m['levou'] as num?)?.toInt() ?? 0,
        devolveu: (m['devolveu'] as num?)?.toInt() ?? 0,
        vendeu: (m['vendeu'] as num?)?.toInt() ?? 0,
        brinde: (m['brinde'] as num?)?.toInt() ?? 0,
        perda: (m['perda'] as num?)?.toInt() ?? 0,
        naMao: (m['na_mao'] as num?)?.toInt() ?? 0,
      );
}

/// Valores da saída (função "acerto_saida").
class AcertoSaida {
  final int qtdVendas;
  final double vendido;
  final double desconto;
  final double taxas;
  final double liquido;
  final double pix;
  final double dinheiro;
  final double debito;
  final double credito;
  final double aReceber;
  final int qtdCanceladas;

  const AcertoSaida({
    this.qtdVendas = 0,
    this.vendido = 0,
    this.desconto = 0,
    this.taxas = 0,
    this.liquido = 0,
    this.pix = 0,
    this.dinheiro = 0,
    this.debito = 0,
    this.credito = 0,
    this.aReceber = 0,
    this.qtdCanceladas = 0,
  });

  double get cartao => debito + credito;

  static double _d(dynamic v) => (v as num?)?.toDouble() ?? 0;

  factory AcertoSaida.fromMap(Map<String, dynamic> m) => AcertoSaida(
        qtdVendas: (m['qtd_vendas'] as num?)?.toInt() ?? 0,
        vendido: _d(m['vendido']),
        desconto: _d(m['desconto']),
        taxas: _d(m['taxas']),
        liquido: _d(m['liquido']),
        pix: _d(m['pix']),
        dinheiro: _d(m['dinheiro']),
        debito: _d(m['debito']),
        credito: _d(m['credito']),
        aReceber: _d(m['a_receber']),
        qtdCanceladas: (m['qtd_canceladas'] as num?)?.toInt() ?? 0,
      );
}
