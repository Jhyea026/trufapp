import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';

/// Uma venda em aberto do cliente: linha da função
/// "vendas_em_aberto_cliente" (inclui as da mão, opção B).
class VendaAberta {
  /// Código interno da venda no banco (usado para receber).
  final int id;

  /// Número da venda dentro da empresa (1, 2, 3...).
  final int? numero;

  /// O número que aparece para as pessoas.
  int get numeroExibir => numero ?? id;

  final DateTime criadoEm;
  final double total;
  final int pontosPendentes;
  final LocalVenda local;
  final int qtdItens;

  /// Falso = da mão com o modo mão desligado: aparece, mas não é recebida.
  final bool podeAbrir;

  const VendaAberta({
    required this.id,
    this.numero,
    required this.criadoEm,
    required this.total,
    required this.pontosPendentes,
    required this.local,
    required this.qtdItens,
    required this.podeAbrir,
  });

  factory VendaAberta.fromMap(Map<String, dynamic> m) => VendaAberta(
        id: (m['id'] as num).toInt(),
        numero: (m['numero'] as num?)?.toInt(),
        criadoEm: DateTime.parse(m['criado_em'] as String).toLocal(),
        total: (m['total'] as num).toDouble(),
        pontosPendentes: (m['pontos_pendentes'] as num?)?.toInt() ?? 0,
        local: m['local'] == 'rua' ? LocalVenda.mao : LocalVenda.estabelecimento,
        qtdItens: (m['qtd_itens'] as num?)?.toInt() ?? 0,
        podeAbrir: m['pode_abrir'] as bool? ?? false,
      );
}
