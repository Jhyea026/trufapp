import 'package:trufapp/app/services/settings/configuracao_cliente.dart';
import 'package:trufapp/app/core/models/venda_registrada.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Monta o texto do comprovante para enviar pelo WhatsApp.
///
///   *TrufApp Teste*                      ← nome da empresa (configuração)
///   *Comprovante*
///   Venda nº 31 · 13/12/2026 17:31
///   Cliente: João Henrique · Ap 302      ← conforme a configuração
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

  static const String agradecimento = 'Obrigado pela preferência!';

  /// Nome do negócio nos textos do WhatsApp (recibos, cobranças): o nome
  /// da empresa de quem está logado; sem ele, "TrufApp".
  static String get nomeNegocio {
    final nome = ConfiguracaoCliente.to.nomeEmpresa.value.trim();
    return nome.isEmpty ? 'TrufApp' : nome;
  }

  static String texto(VendaRegistrada venda) {
    final f = Moeda.formatar;
    final config = ConfiguracaoCliente.to;
    final empresa = config.nomeEmpresa.value.trim();
    final mostrarEmpresa =
        config.comprovanteMostrarEmpresa.value && empresa.isNotEmpty;
    final linhas = <String>[
      '*Comprovante*',
      if (mostrarEmpresa) '*$empresa*',
      '',
      'Venda nº ${venda.numeroExibir} · ${DataHora.formatar(venda.data)}',
      if (_linhaCliente(venda) case final cliente?) cliente,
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

  /// "Cliente: João Henrique · Ap 302", conforme a configuração:
  /// - comprovante_mostrar_cliente desligado → sem linha;
  /// - comprovante_mostrar_unidade (e o apartamento) ligados → com o Ap.
  /// Nulo também quando a venda é sem cliente.
  static String? _linhaCliente(VendaRegistrada venda) {
    final config = ConfiguracaoCliente.to;
    final nome = venda.cliente;
    if (nome == null || !config.comprovanteMostrarCliente.value) return null;

    final ap = config.comprovanteMostrarUnidade.value
        ? config.textoUnidade(venda.unidadeCliente)
        : null;
    return ap == null ? 'Cliente: $nome' : 'Cliente: $nome · $ap';
  }

  /// "Pontos: você tem 9 de 10 🎁", ou nulo se não houver o que mostrar
  /// (venda sem cliente, ou sem brinde cadastrado).
  static String? _linhaPontos(VendaRegistrada venda) {
    final config = ConfiguracaoCliente.to;
    if (!config.fidelidadeAtiva.value ||
        !config.comprovanteMostrarPontos.value) {
      return null;
    }
    final saldo = venda.saldoPontos;
    final meta = venda.metaPontos;
    if (saldo == null || meta == null) return null;
    if (saldo >= meta) {
      return 'Pontos: $saldo · você já pode trocar por um brinde 🎁';
    }
    return 'Pontos: você tem $saldo de $meta 🎁';
  }
}
