import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';

/// Os chips de filtro da tela de Vendas:
///   (Todas) (Pagas) (Pendentes) (Pix) (Dinheiro) (Cartão)
///
/// Canceladas só aparecem em "Todas" (nos outros filtros elas não
/// entram, igual aos totais).
enum FiltroPagamento {
  todas('Todas', null),
  pagas('Pagas', 'pagas'),
  pendentes('Pendentes', 'pendentes'),
  pix('Pix', 'pix'),
  dinheiro('Dinheiro', 'dinheiro'),
  cartao('Cartão', 'cartao');

  /// Texto do chip.
  final String rotulo;

  /// Valor enviado à função resumo_vendas (p_filtro). Nulo = sem filtro.
  final String? valorBanco;

  const FiltroPagamento(this.rotulo, this.valorBanco);

  /// A venda passa neste filtro? Mesma regra da função do banco.
  bool aceita(VendaResumo v) {
    if (this == todas) return true;
    if (v.cancelada) return false;
    return switch (this) {
      pagas => v.pago,
      pendentes => !v.pago,
      pix => v.metodo == 'pix',
      dinheiro => v.metodo == 'dinheiro',
      cartao => v.metodo == 'credito' || v.metodo == 'debito',
      todas => true,
    };
  }
}
