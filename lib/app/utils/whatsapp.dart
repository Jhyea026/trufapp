import 'package:flutter/foundation.dart';
import 'package:trufapp/app/utils/telefone.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre o WhatsApp com uma mensagem pronta, para usar em qualquer parte
/// do app (comprovante, cobrança de fiado, aviso de pedido pronto...).
///
///   WhatsApp.abrir(telefone: '99999998888', texto: 'Olá!');
///   WhatsApp.abrir(telefone: '912345678', ddi: '351', texto: 'Olá!');
///
/// - Com telefone: abre direto na conversa. [ddi] é o país do cadastro;
///   sem ele, vale o Brasil (+55).
/// - Sem telefone: abre o WhatsApp para a pessoa escolher o contato.
/// - O texto aceita a formatação do WhatsApp: *negrito*, _itálico_.
class WhatsApp {
  WhatsApp._(); // só métodos estáticos

  /// Celular (iPhone ou Android), seja no app ou no navegador/PWA.
  static bool get _celular =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;

  /// Monta o link do WhatsApp.
  ///
  /// - No celular: "whatsapp://send", que abre o app do WhatsApp direto,
  ///   sem carregar nenhuma página. No PWA do iPhone, abrir uma página
  ///   (como wa.me) deixava a tela do app em branco ao voltar.
  /// - No computador: "api.whatsapp.com/send", que abre o WhatsApp Web.
  ///   (Não usa wa.me: o redirecionamento dele estraga os emojis.)
  static Uri link({String? telefone, String? ddi, required String texto}) {
    final digitos = Telefone.apenasDigitos(telefone ?? '');
    final pais = Telefone.apenasDigitos(ddi ?? '');
    final numero = digitos.isEmpty
        ? ''
        : pais.isNotEmpty
            ? '$pais$digitos'
            // Sem DDI (cadastro antigo): brasileiro ganha o 55.
            : (digitos.length <= 11 ? '55$digitos' : digitos);
    final destino = numero.isEmpty ? '' : 'phone=$numero&';
    final mensagem = 'text=${Uri.encodeComponent(texto)}';

    return Uri.parse(
      _celular
          ? 'whatsapp://send?$destino$mensagem'
          : 'https://api.whatsapp.com/send?$destino$mensagem',
    );
  }

  /// Abre o WhatsApp. Devolve falso se não conseguiu abrir.
  ///
  /// No navegador (PWA), chame direto no toque do botão, sem esperar
  /// nada antes: o Safari bloqueia janelas abertas fora do toque.
  static Future<bool> abrir({String? telefone, String? ddi, required String texto}) {
    return launchUrl(
      link(telefone: telefone, ddi: ddi, texto: texto),
      mode: LaunchMode.externalApplication,
      // No celular, o link só "chama" o app do WhatsApp: abrindo na
      // própria janela ('_self'), o app não navega para outra página e
      // continua na mesma tela quando você volta. No computador, abre
      // o WhatsApp Web em outra aba ('_blank').
      webOnlyWindowName: _celular ? '_self' : '_blank',
    );
  }
}
