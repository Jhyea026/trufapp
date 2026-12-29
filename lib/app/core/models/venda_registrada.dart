/// Uma linha do comprovante: "2x Trufa de Maracujá ... R$ 5,00".
class ItemRegistrado {
  final String nome;
  final int quantidade;
  final double precoUnitario;

  const ItemRegistrado({
    required this.nome,
    required this.quantidade,
    required this.precoUnitario,
  });

  double get total => precoUnitario * quantidade;
}

/// Venda que acabou de ser gravada no banco.
/// Guarda o que o comprovante (tela de venda finalizada) precisa mostrar.
class VendaRegistrada {
  /// Código interno da venda no banco (usado para abrir a venda).
  final int id;

  /// Número da venda dentro da empresa (1, 2, 3...), o que aparece para
  /// as pessoas. Nulo se não deu para buscar: aí mostra o [id].
  final int? numero;

  /// O número que aparece na tela e no comprovante.
  int get numeroExibir => numero ?? id;
  final DateTime data;

  /// Nome do cliente. Nulo = venda sem cliente.
  final String? cliente;

  /// Apartamento do cliente (ex.: "302"). Opcional.
  final String? unidadeCliente;

  /// Telefone do cliente (só números), para enviar o comprovante.
  final String? telefoneCliente;

  /// Código do país do telefone do cliente (ex.: "55").
  final String? ddiCliente;

  /// Saldo de pontos do cliente depois desta venda e a meta do brinde.
  /// Nulo quando a fidelidade está desligada, a venda é sem cliente ou
  /// não foi possível consultar. Nulo = sem linha de pontos no comprovante.
  final int? saldoPontos;
  final int? metaPontos;

  /// "Estabelecimento" ou "Na mão".
  final String local;

  /// Ex.: "Pix", "Cartão · Crédito", "Pendente".
  final String formaPagamento;

  /// Falso quando é pendente (fiado).
  final bool pago;

  final List<ItemRegistrado> itens;
  final double subtotal;
  final double desconto;
  final double total;

  /// Estimativa da taxa do cartão e do que será recebido.
  /// (O valor oficial fica gravado no banco.)
  final double taxaValor;
  final double valorLiquido;
  final int? idCliente;

  const VendaRegistrada({
    required this.id,
    this.numero,
    required this.data,
    required this.cliente,
    this.unidadeCliente,
    this.telefoneCliente,
    this.ddiCliente,
    this.saldoPontos,
    this.metaPontos,
    this.idCliente,
    required this.local,
    required this.formaPagamento,
    required this.pago,
    required this.itens,
    required this.subtotal,
    required this.desconto,
    required this.total,
    required this.taxaValor,
    required this.valorLiquido,
  });
}
