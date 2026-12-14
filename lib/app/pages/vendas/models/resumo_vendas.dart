/// Números dos quadros da tela de Vendas.
///
/// "Vendido" conta pela data da venda; "Recebido" (líquido, já sem a
/// taxa do cartão) conta pela data do pagamento. Canceladas não entram.
/// Vem da função "resumo_vendas" do banco, que só soma os locais que o
/// usuário pode ver (a mão, só com o modo mão ligado).
class ResumoVendas {
  final double vendidoTotal;
  final int vendidoQtd;
  final double vendidoEstabelecimento;
  final double vendidoMao;
  final double recebido;

  /// Fiados em aberto, de qualquer data.
  final double aReceberTotal;
  final int aReceberQtd;

  const ResumoVendas({
    this.vendidoTotal = 0,
    this.vendidoQtd = 0,
    this.vendidoEstabelecimento = 0,
    this.vendidoMao = 0,
    this.recebido = 0,
    this.aReceberTotal = 0,
    this.aReceberQtd = 0,
  });

  static double _n(dynamic v) => (v as num?)?.toDouble() ?? 0;

  /// [linha]: resultado da função resumo_vendas.
  /// [aReceber]: total e quantidade dos fiados em aberto.
  factory ResumoVendas.fromMap(
    Map<String, dynamic> linha, {
    required double aReceberTotal,
    required int aReceberQtd,
  }) =>
      ResumoVendas(
        vendidoTotal: _n(linha['vendido_total']),
        vendidoQtd: (linha['vendido_qtd'] as num?)?.toInt() ?? 0,
        vendidoEstabelecimento: _n(linha['vendido_casa']),
        vendidoMao: _n(linha['vendido_rua']),
        recebido: _n(linha['recebido_liquido']),
        aReceberTotal: aReceberTotal,
        aReceberQtd: aReceberQtd,
      );
}
