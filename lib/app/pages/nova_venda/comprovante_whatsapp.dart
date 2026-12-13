import 'package:trufapp/app/core/models/venda_registrada.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Monta o texto do comprovante para enviar pelo WhatsApp.
///
///   *TrufApp · Comprovante*
///   Venda nº 31 · 13/12/2026 17:31
///
///   2x Trufa de Maracujá ... R$ 5,00
///   1x Empada de Frango ... R$ 5,00
///
///   *Total: R$ 10,00*
///   Pagamento: Pix ✅
///   Pontos: você tem 9 de 10 🎁
///
///   Obrigado pela preferência!
///
/// Os asteriscos (*texto*) deixam o texto em negrito no WhatsApp.
class ComprovanteWhatsApp {
  ComprovanteWhatsApp._();

  // Fixos por enquanto. Depois podem vir da configuração do negócio.
  static const String nomeNegocio = 'TrufApp';
  static const String agradecimento = 'Obrigado pela preferência!';

  static String texto(VendaRegistrada venda) {
    final f = Moeda.formatar;
    final linhas = <String>[
      '*$nomeNegocio · Comprovante*',
      'Venda nº ${venda.id} · ${DataHora.formatar(venda.data)}',
      '',
      for (final item in venda.itens)
        '${item.quantidade}x ${item.nome} ... ${f(item.total)}',
      '',
      if (venda.desconto > 0) ...[
        'Subtotal: ${f(venda.subtotal)}',
        'Desconto: - ${f(venda.desconto)}',
      ],
      venda.pago
          ? '*Total: ${f(venda.total)}*'
          : '*Total a pagar: ${f(venda.total)}*',
      venda.pago
          ? 'Pagamento: ${venda.formaPagamento} ✅'
          : 'Pagamento: Pendente ⏳',
      if (_linhaPontos(venda) case final pontos?) pontos,
      '',
      agradecimento,
    ];
    return linhas.join('\n');
  }

  /// "Pontos: você tem 9 de 10 🎁", ou nulo se não houver o que mostrar
  /// (venda sem cliente, ou sem brinde cadastrado).
  static String? _linhaPontos(VendaRegistrada venda) {
    final saldo = venda.saldoPontos;
    final meta = venda.metaPontos;
    if (saldo == null || meta == null) return null;
    if (saldo >= meta) {
      return 'Pontos: $saldo · você já pode trocar por um brinde 🎁';
    }
    return 'Pontos: você tem $saldo de $meta 🎁';
  }
}
