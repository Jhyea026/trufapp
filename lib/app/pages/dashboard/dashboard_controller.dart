import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/pages/dashboard/models/resumo_inicio.dart';
import 'package:trufapp/app/pages/home/home_controller.dart';
import 'package:trufapp/app/pages/vendas/models/periodo.dart';
import 'package:trufapp/app/pages/vendas/paineis/escolher_datas_painel.dart';
import 'package:trufapp/app/services/auth/auth_controller.dart';
import 'package:trufapp/app/services/dashboard_service.dart';
import 'package:trufapp/app/services/eventos_venda.dart';
import 'package:trufapp/app/services/vendas_service.dart';

/// Estado da tela Início: período, resumo, olho dos valores e as
/// categorias abertas do "Disponível por categoria".
class DashboardController extends GetxController {
  final DashboardRepository _repo = DashboardRepository();
  final VendasRepository _vendas = VendasRepository();
  AuthController get sessao => AuthController.to;

  /// Hoje · 7 dias · Mês ou datas do calendário (o mesmo da tela Vendas).
  final Rx<Periodo> periodo = Periodo.hoje().obs;
  final Rxn<ResumoInicio> resumo = Rxn<ResumoInicio>();
  final RxBool carregando = false.obs;
  final RxnString erro = RxnString();

  /// Olho: falso = valores em R$ escondidos (as quantidades continuam).
  final RxBool valoresVisiveis = true.obs;

  /// Categorias abertas no bloco "Disponível por categoria".
  final RxSet<String> categoriasAbertas = <String>{}.obs;

  /// O que a pessoa escolheu no olho, enquanto o app está aberto
  /// (id do usuário → visível). Ao abrir o app de novo, vale o padrão
  /// de Configurações › Conta.
  static final Map<String, bool> _olhoNaSessao = {};

  int _buscaAtual = 0;
  late final Worker _escutaVendas;
  late final Worker _escutaPerfil;

  @override
  void onInit() {
    super.onInit();
    _aplicarPadraoDoOlho();
    // O perfil pode chegar depois da tela abrir.
    _escutaPerfil = ever(sessao.perfil, (_) => _aplicarPadraoDoOlho());
    // Venda nova, paga ou cancelada: atualiza. Vários avisos = 1 recarga.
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
    _escutaPerfil.dispose();
    super.onClose();
  }

  void _aplicarPadraoDoOlho() {
    final p = sessao.perfil.value;
    if (p == null) return;
    valoresVisiveis.value = _olhoNaSessao[p.id] ?? !p.esconderValores;
  }

  void alternarValores() {
    valoresVisiveis.toggle();
    final id = sessao.perfil.value?.id;
    if (id != null) _olhoNaSessao[id] = valoresVisiveis.value;
  }

  void selecionarPeriodo(Periodo novo) {
    final atual = periodo.value;
    if (atual.tipo == novo.tipo &&
        atual.inicio == novo.inicio &&
        atual.fim == novo.fim)
      return;
    periodo.value = novo;
    carregar();
  }

  /// Chip do calendário: o mesmo painel da tela de Vendas.
  Future<void> abrirCalendario() async {
    final escolhido = await EscolherDatasPainel.abrir(
      diasComVenda: _vendas.diasComVenda,
      atual: periodo.value,
    );
    if (escolhido != null) selecionarPeriodo(escolhido);
  }

  void alternarCategoria(String nome) {
    if (!categoriasAbertas.remove(nome)) categoriasAbertas.add(nome);
  }

  Future<void> carregar() async {
    final buscaId = ++_buscaAtual;
    carregando.value = true;
    erro.value = null;
    try {
      final r = await _repo.resumo(periodo.value);
      if (buscaId != _buscaAtual) return; // chegou uma busca mais nova
      resumo.value = r;
    } catch (_) {
      if (buscaId != _buscaAtual) return;
      erro.value = 'Não foi possível carregar o resumo.';
    } finally {
      if (buscaId == _buscaAtual) carregando.value = false;
    }
  }

  /// Card Pendentes: abre a aba Vendas filtrada em Pendentes, do
  /// fiado mais antigo até hoje.
  Future<void> verFiados() async {
    DateTime? desde;
    try {
      desde = await _repo.fiadoMaisAntigo();
    } catch (_) {
      _aviso('Confira a conexão com a internet e tente de novo.');
      return;
    }
    if (desde == null) {
      _aviso('Nenhum fiado em aberto.');
      return;
    }
    Get.find<HomeController>().abrirVendasPendentes(desde);
  }

  /// "Ver estoque": abre Produtos › Estoque com o filtro "baixo".
  void verEstoque() => Get.find<HomeController>().abrirEstoqueBaixo();

  void _aviso(String texto) => Get.snackbar(
    'Pendentes',
    texto,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(16),
  );
}
