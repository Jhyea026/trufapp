import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';

/// Uma compra do histórico do cliente: linha da função
/// "vendas_do_cliente" do Supabase (inclui as da mão, opção B).
class CompraCliente {
  /// Código interno da venda no banco (usado para abrir a venda).
  final int id;

  /// Número da venda dentro da empresa (1, 2, 3...).
  final int? numero;

  /// O número que aparece para as pessoas.
  int get numeroExibir => numero ?? id;

  final DateTime criadoEm;
  final DateTime? pagoEm;
  final DateTime? canceladaEm;

  /// 'pix', 'dinheiro', 'credito', 'debito' ou 'pendente'.
  final String metodo;
  final bool pago;
  final double total;
  final LocalVenda local;
  final int qtdItens;

  /// Falso = venda da mão com o modo mão desligado: aparece, mas não abre.
  final bool podeAbrir;

  /// Total do mês desta compra (mês inteiro, sem canceladas), calculado
  /// pelo banco para ficar certo mesmo com a lista paginada.
  final double totalMes;

  const CompraCliente({
    required this.id,
    this.numero,
    required this.criadoEm,
    required this.metodo,
    required this.pago,
    required this.total,
    required this.local,
    required this.qtdItens,
    required this.podeAbrir,
    required this.totalMes,
    this.pagoEm,
    this.canceladaEm,
  });

  factory CompraCliente.fromMap(Map<String, dynamic> m) {
    DateTime? data(String chave) =>
        m[chave] == null ? null : DateTime.parse(m[chave] as String).toLocal();

    return CompraCliente(
      id: (m['id'] as num).toInt(),
      numero: (m['numero'] as num?)?.toInt(),
      criadoEm: data('criado_em')!,
      pagoEm: data('pago_em'),
      canceladaEm: data('cancelada_em'),
      metodo: m['metodo'] as String,
      pago: m['pago'] as bool,
      total: (m['total'] as num).toDouble(),
      local: m['local'] == 'rua' ? LocalVenda.mao : LocalVenda.estabelecimento,
      qtdItens: (m['qtd_itens'] as num?)?.toInt() ?? 0,
      podeAbrir: m['pode_abrir'] as bool? ?? false,
      totalMes: (m['total_mes'] as num?)?.toDouble() ?? 0,
    );
  }

  bool get cancelada => canceladaEm != null;
  bool get pendente => !pago && !cancelada;

  /// Mês da compra, para agrupar o histórico.
  DateTime get mes => DateTime(criadoEm.year, criadoEm.month);

  String get metodoTexto => switch (metodo) {
        'pix' => 'Pix',
        'dinheiro' => 'Dinheiro',
        'credito' => 'Crédito',
        'debito' => 'Débito',
        _ => 'Pendente',
      };

  String get itensTexto => qtdItens == 1 ? '1 item' : '$qtdItens itens';
}
