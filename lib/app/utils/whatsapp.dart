import 'package:trufapp/app/utils/telefone.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre o WhatsApp com uma mensagem pronta, para usar em qualquer parte
/// do app (comprovante, cobrança de fiado, aviso de pedido pronto...).
///
///   WhatsApp.abrir(telefone: '99999998888', texto: 'Olá!');
///
/// - Com telefone: abre direto na conversa (o +55 é colocado sozinho).
/// - Sem telefone: abre o WhatsApp para a pessoa escolher o contato.
/// - O texto aceita a formatação do WhatsApp: *negrito*, _itálico_.
class WhatsApp {
  WhatsApp._(); // só métodos estáticos

  /// Monta o link do WhatsApp.
  ///
  /// Usa api.whatsapp.com/send em vez de wa.me: o wa.me redireciona
  /// para esse mesmo endereço e, no redirecionamento, estraga os emojis
  /// (eles chegam como "�"). Indo direto, o texto chega intacto.
  static Uri link({String? telefone, required String texto}) {
    final digitos = Telefone.apenasDigitos(telefone ?? '');
    // Telefone brasileiro (10 ou 11 dígitos) ganha o código do país.
    final numero = digitos.isEmpty
        ? ''
        : (digitos.length <= 11 ? '55$digitos' : digitos);
    final destino = numero.isEmpty ? '' : 'phone=$numero&';
    return Uri.parse(
      'https://api.whatsapp.com/send?${destino}text=${Uri.encodeComponent(texto)}',
    );
  }

  /// Abre o WhatsApp. Devolve falso se não conseguiu abrir.
  ///
  /// No navegador (PWA), chame direto no toque do botão, sem esperar
  /// nada antes: o Safari bloqueia janelas abertas fora do toque.
  static Future<bool> abrir({String? telefone, required String texto}) {
    return launchUrl(
      link(telefone: telefone, texto: texto),
      mode: LaunchMode.externalApplication,
    );
  }
}
