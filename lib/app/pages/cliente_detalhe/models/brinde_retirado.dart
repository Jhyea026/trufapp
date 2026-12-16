import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';

/// Um brinde retirado pelo cliente: linha da função "brindes_do_cliente".
class BrindeRetirado {
  final int id;
  final DateTime criadoEm;
  final LocalVenda local;
  final String? entreguePor;
  final int pontos;

  /// Ex.: "1x Controle Pet, 2x Limpol Neutro".
  final String itens;
  final DateTime? canceladaEm;
  final String? motivoCancelamento;

  /// Falso = saiu da mão e o modo mão está desligado.
  final bool podeAbrir;

  const BrindeRetirado({
    required this.id,
    required this.criadoEm,
    required this.local,
    required this.pontos,
    required this.itens,
    required this.podeAbrir,
    this.entreguePor,
    this.canceladaEm,
    this.motivoCancelamento,
  });

  factory BrindeRetirado.fromMap(Map<String, dynamic> m) => BrindeRetirado(
        id: (m['id'] as num).toInt(),
        criadoEm: DateTime.parse(m['criado_em'] as String).toLocal(),
        local: m['local'] == 'rua' ? LocalVenda.mao : LocalVenda.estabelecimento,
        entreguePor: m['entregue_por'] as String?,
        pontos: (m['pontos_total'] as num).toInt(),
        itens: m['itens'] as String? ?? '',
        canceladaEm: m['cancelada_em'] == null
            ? null
            : DateTime.parse(m['cancelada_em'] as String).toLocal(),
        motivoCancelamento: m['motivo_cancelamento'] as String?,
        podeAbrir: m['pode_abrir'] as bool? ?? false,
      );

  bool get cancelado => canceladaEm != null;
}
