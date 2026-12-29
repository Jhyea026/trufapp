import 'package:trufapp/app/pages/cliente_detalhe/models/venda_aberta.dart';
import 'package:trufapp/app/pages/nova_venda/comprovante_whatsapp.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Mensagens prontas do WhatsApp da tela de Clientes. Usam o mesmo nome
/// do negócio e o mesmo agradecimento do comprovante de venda.
class MensagensCliente {
  MensagensCliente._();

  static String _primeiroNome(String nome) =>
      nome.trim().split(RegExp(r'\s+')).first;

  /// Cobrança das vendas em aberto:
  ///   Olá, João! Tudo bem? 😊
  ///   Passando para lembrar das compras em aberto:
  ///   • 13/12 · R$ 10,00
  ///   *Total: R$ 31,00*
  static String cobranca(String nomeCliente, List<VendaAberta> abertas) {
    final total = abertas.fold(0.0, (s, v) => s + v.total);
    return [
      'Olá, ${_primeiroNome(nomeCliente)}! Tudo bem? 😊',
      'Passando para lembrar das compras em aberto:',
      '',
      for (final v in abertas)
        '• ${DataHora.diaMes(v.criadoEm)} · ${Moeda.formatar(v.total)}',
      '*Total: ${Moeda.formatar(total)}*',
      '',
      ComprovanteWhatsApp.agradecimento,
    ].join('\n');
  }

  /// Recibo do "Receber tudo":
  ///   *TrufApp · Recibo*
  ///   Recebemos R$ 24,00 (Pix) referente às compras:
  ///   • 13/12 · R$ 10,00
  static String recibo({
    required String nomeCliente,
    required List<VendaAberta> pagas,
    required String formaPagamento,
  }) {
    final total = pagas.fold(0.0, (s, v) => s + v.total);
    return [
      '*${ComprovanteWhatsApp.nomeNegocio} · Recibo*',
      'Olá, ${_primeiroNome(nomeCliente)}!',
      'Recebemos ${Moeda.formatar(total)} ($formaPagamento) referente '
          '${pagas.length == 1 ? 'à compra' : 'às compras'}:',
      for (final v in pagas)
        '• ${DataHora.diaMes(v.criadoEm)} · ${Moeda.formatar(v.total)}',
      '',
      ComprovanteWhatsApp.agradecimento,
    ].join('\n');
  }

  /// Aviso do brinde retirado:
  ///   🎁 *Brinde retirado*
  ///   2x Controle Pet
  ///   Pontos usados: 20 · Saldo: 14 pontos
  static String brinde({
    required String nomeCliente,
    required List<String> itens,
    required int pontosUsados,
    required int saldo,
  }) {
    return [
      '🎁 *${ComprovanteWhatsApp.nomeNegocio} · Brinde retirado*',
      'Olá, ${_primeiroNome(nomeCliente)}! Aproveite:',
      for (final item in itens) '• $item',
      '',
      'Pontos usados: $pontosUsados',
      'Saldo: $saldo ${saldo == 1 ? 'ponto' : 'pontos'}',
      '',
      ComprovanteWhatsApp.agradecimento,
    ].join('\n');
  }
}
