import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/pages/vendas/models/filtro_pagamento.dart';
import 'package:trufapp/app/pages/vendas/models/periodo.dart';
import 'package:trufapp/app/pages/vendas/models/resumo_vendas.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';
import 'package:trufapp/app/pages/vendas/paineis/marcar_pago_painel.dart';
import 'package:trufapp/app/pages/vendas_detalhes/models/venda_detalhe.dart';
import 'package:trufapp/app/services/eventos_venda.dart';
import 'package:trufapp/app/services/vendas_service.dart';
import 'package:trufapp/app/utils/data_hora.dart';

/// Um dia da lista: a data, o total do dia e as vendas dele.
typedef GrupoDia = ({DateTime dia, double total, List<VendaResumo> vendas});

/// Estado da tela de Vendas: período, local, totais e lista.
class VendasController extends GetxController {
  final VendasRepository _repository = VendasRepository();

  // ---------------------------------------------------------------------------
  // FILTROS
  // ---------------------------------------------------------------------------

  final Rx<Periodo> periodo = Periodo.hoje().obs;

  /// Local escolhido. Nulo = todos os que o usuário pode ver.
  final Rx<LocalVenda?> local = Rx<LocalVenda?>(null);

  /// Mostrar a mão (seletor de local e divisão dos totais)?
  /// Sempre, para todos os usuários. O que cada um vê da mão quem decide
  /// é o banco: o admin vê todas as mãos; os outros, a própria (com a
  /// saída aberta) e os fiados das saídas deles.
  final RxBool modoMao = true.obs;

  void selecionarPeriodo(Periodo novo) {
    periodo.value = novo;
    carregar();
  }

  void selecionarLocal(LocalVenda? novo) {
    local.value = novo;
    carregar();
  }

  /// Filtro de pagamento. Filtra a lista já carregada e atualiza os
  /// totais (Vendido e Recebido passam a contar só o filtro).
  final Rx<FiltroPagamento> filtro = FiltroPagamento.todas.obs;

  void selecionarFiltro(FiltroPagamento novo) {
    if (filtro.value == novo) return;
    filtro.value = novo;
    carregar();
  }

  /// Usado pelo "Ver" dos fiados do Início: período de [desde] até
  /// hoje, todos os locais, filtro Pendentes e sem busca.
  void mostrarPendentes(DateTime desde) {
    periodo.value = Periodo.personalizado(desde, DateTime.now());
    local.value = null;
    filtro.value = FiltroPagamento.pendentes;
    buscaController.clear();
    carregar();
  }

  /// Texto da busca. Só filtra a lista; não muda os totais.
  final buscaController = TextEditingController();
  final RxString busca = ''.obs;

  // ---------------------------------------------------------------------------
  // DADOS
  // ---------------------------------------------------------------------------

  final RxList<VendaResumo> vendas = <VendaResumo>[].obs;
  final Rx<ResumoVendas> resumo = const ResumoVendas().obs;
  final RxBool carregando = false.obs;
  final RxnString erro = RxnString();

  /// Conta as buscas, para ignorar uma resposta antiga que chegue depois
  /// de uma mais nova (ex.: trocar de período rápido).
  int _buscaAtual = 0;

  /// Escuta do aviso "as vendas mudaram" (venda nova, paga, cancelada).
  late final Worker _escutaVendas;

  @override
  void onInit() {
    super.onInit();
    buscaController.addListener(() => busca.value = buscaController.text);
    // Vários avisos seguidos viram uma única recarga.
    _escutaVendas = debounce(
      EventosVenda.to.versao,
      (_) => carregar(),
      time: const Duration(milliseconds: 300),
    );
    carregar();
  }

  @override
  void onClose() {
    _escutaVendas.dispose();
    buscaController.dispose();
    super.onClose();
  }

  /// Busca, ao mesmo tempo, a lista e os totais.
  Future<void> carregar() async {
    final buscaId = ++_buscaAtual;
    carregando.value = true;
    erro.value = null;
    try {
      const modo = true;
      final localUsado = local.value;

      final resultados = await Future.wait<dynamic>([
        _repository.buscarVendas(periodo.value, local: localUsado),
        _repository.buscarResumo(
          periodo.value,
          local: localUsado,
          filtro: filtro.value,
        ),
      ]);
      if (buscaId != _buscaAtual) return;

      modoMao.value = modo;
      local.value = localUsado;
      vendas.assignAll(resultados[0] as List<VendaResumo>);
      resumo.value = resultados[1] as ResumoVendas;
    } catch (_) {
      if (buscaId != _buscaAtual) return;
      erro.value = 'Não foi possível carregar as vendas.';
    } finally {
      if (buscaId == _buscaAtual) carregando.value = false;
    }
  }

  /// "Marcar como pago" do card: abre o painel de receber. Se pagou,
  /// oferece enviar o comprovante. (A lista e os totais se atualizam
  /// sozinhos pelo aviso de "vendas mudaram".)
  Future<void> marcarComoPago(VendaResumo venda) async {
    final pagou = await MarcarPagoPainel.abrir(venda);
    if (!pagou) return;

    VendaDetalhe? detalhe;
    try {
      detalhe = await _repository.buscarDetalhe(venda.id);
    } catch (_) {
      return; // sem o detalhe, só não oferece o comprovante
    }
    if (detalhe != null && detalhe.venda.pago) {
      await MarcarPagoPainel.oferecerComprovante(detalhe);
    }
  }

  /// Para os pontinhos do calendário de datas.
  Future<Set<DateTime>> diasComVenda(DateTime mes) =>
      _repository.diasComVenda(mes);

  // ---------------------------------------------------------------------------
  // LISTA AGRUPADA
  // ---------------------------------------------------------------------------

  /// Há busca ou filtro ativo? (muda a mensagem da lista vazia)
  bool get filtrando =>
      filtro.value != FiltroPagamento.todas || busca.value.trim().isNotEmpty;

  /// Vendas do período que passam no filtro e na busca.
  List<VendaResumo> get vendasFiltradas => vendas
      .where((v) => filtro.value.aceita(v) && v.combinaCom(busca.value))
      .toList();

  /// Vendas filtradas, agrupadas por dia, do mais recente para o mais
  /// antigo. Dias sem venda não aparecem. O total do dia não conta as
  /// canceladas.
  List<GrupoDia> get grupos {
    final porDia = <DateTime, List<VendaResumo>>{};
    for (final venda in vendasFiltradas) {
      porDia.putIfAbsent(DataHora.soDia(venda.criadoEm), () => []).add(venda);
    }

    final dias = porDia.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final dia in dias)
        (
          dia: dia,
          total: porDia[dia]!
              .where((v) => !v.cancelada)
              .fold(0.0, (soma, v) => soma + v.total),
          vendas: porDia[dia]!,
        ),
    ];
  }

  /// Mensagem da lista vazia, conforme o período e os filtros.
  String get mensagemVazia => filtrando
      ? 'Nenhuma venda encontrada'
      : switch (periodo.value.tipo) {
          TipoPeriodo.hoje => 'Nenhuma venda hoje',
          TipoPeriodo.ontem => 'Nenhuma venda ontem',
          _ => 'Nenhuma venda neste período',
        };
}
