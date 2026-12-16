import 'package:trufapp/app/pages/clientes/models/cliente_resumo.dart';

/// Os chips de filtro da tela de Clientes:
///   (Todos) (A receber) (Brinde) (Sumidos)
enum FiltroCliente {
  todos('Todos'),
  aReceber('A receber'),
  brinde('Brinde'),
  sumidos('Sumidos');

  final String rotulo;
  const FiltroCliente(this.rotulo);

  /// Dias sem comprar para entrar em "Sumidos" (pode mudar depois).
  static const diasSumido = 30;

  bool aceita(ClienteResumo c) => switch (this) {
        todos => true,
        aReceber => c.temFiado,
        brinde => c.temBrinde,
        sumidos => c.sumido(dias: diasSumido),
      };

  /// Ordem da lista em cada filtro:
  /// - A receber: quem deve mais primeiro;
  /// - Brinde: quem tem mais pontos primeiro;
  /// - Sumidos: quem está há mais tempo sem comprar primeiro;
  /// - Todos: por nome (como vem do banco).
  int comparar(ClienteResumo a, ClienteResumo b) => switch (this) {
        aReceber => b.fiadoTotal.compareTo(a.fiadoTotal),
        brinde => b.saldoPontos.compareTo(a.saldoPontos),
        sumidos => (b.diasSemComprar ?? 0).compareTo(a.diasSemComprar ?? 0),
        todos => 0,
      };
}
