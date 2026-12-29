import 'package:trufapp/app/core/models/venda_registrada.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';

/// Um item da venda, como aparece no detalhe.
class ItemDetalhe {
  final String nome;
  final int quantidade;
  final double precoUnitario;
  final double total;

  /// Item trocado por pontos (brinde).
  final bool resgate;
  final int pontosGastos;

  const ItemDetalhe({
    required this.nome,
    required this.quantidade,
    required this.precoUnitario,
    required this.total,
    this.resgate = false,
    this.pontosGastos = 0,
  });

  /// [m]: linha de item_venda com o produto junto ("produto": {"nome"}).
  factory ItemDetalhe.fromMap(Map<String, dynamic> m) {
    final quantidade = (m['quantidade'] as num).toInt();
    final preco = (m['preco_unitario'] as num).toDouble();
    return ItemDetalhe(
      nome: (m['produto'] as Map?)?['nome'] as String? ?? 'Produto',
      quantidade: quantidade,
      precoUnitario: preco,
      total: (m['total'] as num?)?.toDouble() ?? preco * quantidade,
      resgate: m['resgate'] as bool? ?? false,
      pontosGastos: (m['pontos_gastos'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Tudo o que a tela de detalhe mostra de uma venda.
///
/// [venda] traz o que a lista já tinha (cliente, datas, local...);
/// o resto é o que só o detalhe precisa.
class VendaDetalhe {
  final VendaResumo venda;
  final int? idCliente;
  final double subtotal;
  final double desconto;

  /// Taxa do cartão gravada pelo banco no pagamento (0 fora do cartão).
  final double taxaPercentual;
  final double taxaValor;

  final String? motivoCancelamento;
  final List<ItemDetalhe> itens;

  /// Pontos que o cliente ganhou com esta venda.
  final int pontosGanhos;

  /// Pontos que o cliente ganha quando o fiado for pago.
  final int pontosPendentes;

  /// Saldo atual do cliente e meta do brinde, para o comprovante.
  /// Nulos com a fidelidade desligada ou venda sem cliente.
  final int? saldoPontos;
  final int? metaPontos;

  const VendaDetalhe({
    required this.venda,
    required this.idCliente,
    required this.subtotal,
    required this.desconto,
    required this.taxaPercentual,
    required this.taxaValor,
    required this.motivoCancelamento,
    required this.itens,
    required this.pontosGanhos,
    required this.pontosPendentes,
    this.saldoPontos,
    this.metaPontos,
  });

  /// [linha]: linha da view v_vendas_lista.
  factory VendaDetalhe.fromMap(
    Map<String, dynamic> linha, {
    required List<ItemDetalhe> itens,
    required int pontosGanhos,
    int? saldoPontos,
    int? metaPontos,
  }) {
    double n(String chave) => (linha[chave] as num?)?.toDouble() ?? 0;
    return VendaDetalhe(
      venda: VendaResumo.fromMap(linha),
      idCliente: (linha['id_cliente'] as num?)?.toInt(),
      subtotal: n('subtotal'),
      desconto: n('desconto'),
      taxaPercentual: n('taxa_percentual'),
      taxaValor: n('taxa_valor'),
      motivoCancelamento: linha['motivo_cancelamento'] as String?,
      itens: itens,
      pontosGanhos: pontosGanhos,
      pontosPendentes: (linha['pontos_pendentes'] as num?)?.toInt() ?? 0,
      saldoPontos: saldoPontos,
      metaPontos: metaPontos,
    );
  }

  /// Pontos usados em brindes nesta venda.
  int get pontosGastos => itens.fold(0, (soma, i) => soma + i.pontosGastos);

  /// "Pix", "Dinheiro", "Cartão · Crédito", "Cartão · Débito" ou "Pendente".
  String get formaPagamento => switch (venda.metodo) {
    'credito' => 'Cartão · Crédito',
    'debito' => 'Cartão · Débito',
    _ => venda.metodoTexto,
  };

  /// Converte para o modelo do comprovante, para reaproveitar o mesmo
  /// texto do WhatsApp da venda finalizada.
  VendaRegistrada paraComprovante() => VendaRegistrada(
    id: venda.id,
    numero: venda.numero,
    data: venda.criadoEm,
    cliente: venda.cliente,
    unidadeCliente: venda.clienteUnidade,
    telefoneCliente: venda.clienteTelefone,
    saldoPontos: saldoPontos,
    metaPontos: metaPontos,
    local: venda.local == LocalVenda.mao ? 'Na mão' : 'Estabelecimento',
    formaPagamento: formaPagamento,
    pago: venda.pago,
    itens: [
      for (final item in itens)
        ItemRegistrado(
          nome: item.resgate ? '${item.nome} (brinde)' : item.nome,
          quantidade: item.quantidade,
          precoUnitario: item.resgate ? 0 : item.precoUnitario,
        ),
    ],
    subtotal: subtotal,
    desconto: desconto,
    total: venda.total,
    taxaValor: taxaValor,
    valorLiquido: venda.valorLiquido ?? venda.total,
  );
}
