/// Uma linha do extrato de estoque do produto (função "extrato_estoque").
class MovimentoEstoque {
  final int id;
  final DateTime criadoEm;

  /// Tipo no banco: producao, entrada_compra, venda, cancelamento_venda,
  /// perda, ajuste, brinde, cancelamento_brinde, transferencia, devolucao.
  final String tipo;
  final int delta;

  /// 'casa' ou 'rua'.
  final String local;
  final String? motivo;
  final String? observacao;
  final double? custoUnitario;
  final String? usuario;
  final int? idVenda;

  /// Número da venda dentro da empresa (o que aparece para as pessoas).
  final int? numeroVenda;
  final int? idResgateBrinde;

  /// Número da venda que aparece no extrato (sem ele, o código interno).
  int? get vendaExibir => numeroVenda ?? idVenda;

  const MovimentoEstoque({
    required this.id,
    required this.criadoEm,
    required this.tipo,
    required this.delta,
    required this.local,
    this.motivo,
    this.observacao,
    this.custoUnitario,
    this.usuario,
    this.idVenda,
    this.numeroVenda,
    this.idResgateBrinde,
  });

  factory MovimentoEstoque.fromMap(Map<String, dynamic> m) => MovimentoEstoque(
        id: (m['id'] as num).toInt(),
        criadoEm: DateTime.parse(m['criado_em'] as String).toLocal(),
        tipo: m['tipo'] as String,
        delta: (m['delta'] as num).toInt(),
        local: m['local'] as String? ?? 'casa',
        motivo: m['motivo'] as String?,
        observacao: m['observacao'] as String?,
        custoUnitario: (m['custo_unitario'] as num?)?.toDouble(),
        usuario: m['usuario'] as String?,
        idVenda: (m['id_venda'] as num?)?.toInt(),
        numeroVenda: (m['numero_venda'] as num?)?.toInt(),
        idResgateBrinde: (m['id_resgate_brinde'] as num?)?.toInt(),
      );

  /// "Produção", "Compra", "Venda #71", "Perda · Vencido"...
  String get titulo {
    final base = switch (tipo) {
      'producao' => 'Produção',
      'entrada_compra' => 'Compra',
      'venda' => vendaExibir == null ? 'Venda' : 'Venda #$vendaExibir',
      'cancelamento_venda' => vendaExibir == null
          ? 'Venda cancelada'
          : 'Venda #$vendaExibir cancelada',
      'perda' => 'Perda',
      'ajuste' => 'Ajuste',
      'brinde' => 'Brinde',
      'cancelamento_brinde' => 'Brinde cancelado',
      'transferencia' => 'Transferência',
      'devolucao' => 'Devolução',
      _ => tipo,
    };
    final m = motivo?.trim();
    if (m == 'Ajuste de contagem') return 'Contagem';
    return (m == null || m.isEmpty || tipo == 'ajuste') ? base : '$base · $m';
  }

  bool get daMao => local == 'rua';
}
