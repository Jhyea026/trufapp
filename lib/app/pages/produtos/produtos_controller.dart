import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/models/produto_model.dart';
import 'package:trufapp/app/pages/produtos/saida/models/saida_models.dart';
import 'package:trufapp/app/services/saida_service.dart';
import 'package:trufapp/app/services/settings/configuracao_cliente.dart';
import 'package:trufapp/app/core/components/_dialogs/bottomsheets/novo_produto/produto_service.dart';

/// Aba da tela Produtos.
enum AbaProdutos { produtos, estoque }

class ProdutosController extends GetxController {
  final ProdutoService _produtoService = ProdutoService();
  final SaidaService _saidaService = SaidaService();

  /// Minha saída aberta (nula = não estou na rua).
  final Rxn<SaidaAberta> minhaSaida = Rxn<SaidaAberta>();

  /// Liberado pelo admin para vender na rua (sem isso o botão não aparece).
  final RxBool podeVenderRua = false.obs;

  final RxList<Produto> produtos = <Produto>[].obs;
  final RxBool carregando = false.obs;
  final RxString termoBusca = ''.obs;
  final buscaController = TextEditingController();

  /// Produtos | Estoque
  final Rx<AbaProdutos> aba = AbaProdutos.produtos.obs;

  /// Chip de categoria escolhido (nulo = Todos).
  final RxnString categoria = RxnString();

  /// Aba Estoque: mostrar só os produtos com estoque baixo.
  final RxBool soEstoqueBaixo = false.obs;

  /// Estoque baixo: até este número fica laranja; 0 fica vermelho.
  /// Vem de Configurações › Negócio › Estoque (o mesmo da tela Início).
  static int get estoqueBaixo => ConfiguracaoCliente.to.estoqueAlerta.value;

  /// Estoque que conta para o alerta: Estabelecimento + mão.
  static int totalDe(Produto p) => p.estoqueCasa + p.estoqueRua;

  @override
  void onInit() {
    super.onInit();
    carregarProdutos();
  }

  Future<void> carregarProdutos() async {
    try {
      carregando.value = true;
      update();
      // Relê também o número do alerta (o admin pode ter mudado).
      final r = await Future.wait<dynamic>([
        _produtoService.listarProdutos(termoBusca: termoBusca.value),
        ConfiguracaoCliente.to.carregar(),
      ]);
      final lista = r[0] as List<Produto>;
      produtos.assignAll(lista);
      await carregarSaida();
    } catch (e) {
      Get.snackbar('Erro', 'Não foi possível carregar os produtos: $e');
    } finally {
      carregando.value = false;
      update();
    }
  }

  /// Recarrega a minha saída aberta (faixa "Você está na rua").
  Future<void> carregarSaida() async {
    try {
      final r = await Future.wait([
        _saidaService.minhaSaidaAberta(),
        _saidaService.podeVenderRua(),
      ]);
      minhaSaida.value = r[0] as SaidaAberta?;
      podeVenderRua.value = r[1] as bool;
    } catch (_) {
      minhaSaida.value = null;
      podeVenderRua.value = false;
    }
    update();
  }

  void buscar(String termo) {
    termoBusca.value = termo;
    carregarProdutos();
  }

  void trocarAba(AbaProdutos nova) {
    aba.value = nova;
    update();
  }

  void alternarEstoqueBaixo() {
    soEstoqueBaixo.toggle();
    update();
  }

  /// Quantos produtos ativos estão com estoque baixo (Estabelecimento +
  /// mão), com o mesmo número da tela Início.
  int get qtdEstoqueBaixo => produtos
      .where((p) => p.ativo && totalDe(p) <= estoqueBaixo)
      .length;

  void escolherCategoria(String? nome) {
    categoria.value = nome;
    update();
  }

  /// Categorias que aparecem nos chips (só as que têm produto).
  List<String> get categorias {
    final nomes = produtos
        .map((p) => p.categoriaNome)
        .whereType<String>()
        .toSet()
        .toList()
      ..sort();
    return nomes;
  }

  /// Lista com o filtro de categoria. Na aba Produtos os ativos vêm
  /// primeiro e os inativos no fim; na aba Estoque só os ativos.
  List<Produto> get produtosFiltrados {
    final base = produtos.where(
      (p) => categoria.value == null || p.categoriaNome == categoria.value,
    );
    if (aba.value == AbaProdutos.estoque) {
      return base
          .where((p) => p.ativo)
          .where((p) => !soEstoqueBaixo.value || totalDe(p) <= estoqueBaixo)
          .toList();
    }
    return [
      ...base.where((p) => p.ativo),
      ...base.where((p) => !p.ativo),
    ];
  }

  /// Cor do número de estoque: vermelho (0), laranja (baixo) ou nula
  /// (usa a cor normal do card). Passe o total (totalDe).
  static Color? corEstoque(int quantidade) {
    if (quantidade <= 0) return Colors.red.shade700;
    if (quantidade <= estoqueBaixo) return Colors.orange.shade800;
    return null;
  }

  @override
  void onClose() {
    buscaController.dispose();
    super.onClose();
  }
}
