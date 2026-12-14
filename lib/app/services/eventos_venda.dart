import 'package:get/get.dart';

/// Aviso central de "as vendas mudaram", ativo no app inteiro.
///
/// Quem muda uma venda avisa:
///   EventosVenda.to.avisar();          // venda nova, paga ou cancelada
///
/// Quem mostra vendas escuta (ex.: no onInit de um controller):
///   ever(EventosVenda.to.versao, (_) => carregar());
///
/// Assim a Nova venda não precisa conhecer a tela de Vendas (nem a de
/// Início ou Clientes, no futuro): ela só avisa que algo mudou.
class EventosVenda extends GetxService {
  /// Muda de valor a cada aviso. Quem escuta reage à mudança.
  final RxInt versao = 0.obs;

  void avisar() => versao.value++;

  /// Acesso único: cria na primeira vez e mantém viva até o app fechar.
  static EventosVenda get to => Get.isRegistered<EventosVenda>()
      ? Get.find<EventosVenda>()
      : Get.put(EventosVenda(), permanent: true);
}
