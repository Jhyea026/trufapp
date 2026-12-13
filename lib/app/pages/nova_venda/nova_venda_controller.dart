import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/models/cliente_venda.dart';
import 'package:trufapp/app/core/models/produto_venda.dart';
import 'package:trufapp/app/pages/nova_venda/nova_venda_services.dart';

/// Controla o estado da nova venda: passos, produtos, itens escolhidos e total.
class NovaVendaController extends GetxController {
  /// Nomes dos passos, na ordem em que aparecem.
  final List<String> titulosPassos = const ['Produtos', 'Cliente', 'Pagamento'];

  /// Índice do passo atual (0 = Produtos, 1 = Cliente, 2 = Pagamento).
  final RxInt passoAtual = 0.obs;

  bool get primeiroPasso => passoAtual.value == 0;
  bool get ultimoPasso => passoAtual.value == titulosPassos.length - 1;

  /// Texto do botão principal do rodapé.
  String get textoAcao => ultimoPasso ? 'Finalizar' : 'Continuar';

  bool get podeAvancar {
    switch (passoAtual.value) {
      case 0:
        return totalItens > 0;
      case 1:
        return clienteSelecionado.value != null || vendaSemCliente.value;
      default:
        return true;
    }
  }

  /// Vai para o próximo passo ou, no último, finaliza a venda.
  void avancar() {
    if (!podeAvancar) return;
    if (ultimoPasso) {
      finalizarVenda();
    } else {
      passoAtual.value++;
    }
  }

  /// Volta um passo. No primeiro passo, fecha a página.
  void voltar() {
    if (primeiroPasso) {
      Get.back();
    } else {
      passoAtual.value--;
    }
  }

  /// Fecha a nova venda sem salvar.
  void cancelar() => Get.back();

  void finalizarVenda() {}

  // ---------------------------------------------------------------------------
  // PRODUTOS, BUSCA E CATEGORIA
  // ---------------------------------------------------------------------------

  final NovaVendaRepository _repository = NovaVendaRepository();

  /// Todos os produtos disponíveis para venda.
  final RxList<ProdutoVenda> produtos = <ProdutoVenda>[].obs;

  /// Enquanto busca os produtos no banco.
  final RxBool carregando = false.obs;

  /// Mensagem de erro, se a busca falhar. Nulo = sem erro.
  final RxnString erro = RxnString();

  /// De qual estoque a venda sai. Segue o "modo mão" do usuário:
  /// ligado = Na mão (rua), desligado = Estabelecimento (casa).
  final Rx<LocalEstoque> localEstoque = LocalEstoque.estabelecimento.obs;

  /// Texto do campo de busca.
  final TextEditingController buscaController = TextEditingController();
  final RxString termoBusca = ''.obs;

  static const String todasCategorias = 'Todos';
  final RxString categoriaSelecionada = todasCategorias.obs;

  /// "Todos" + as categorias que existem nos produtos, sem repetir.
  List<String> get categorias => [
    todasCategorias,
    ...{for (final p in produtos) p.categoria},
  ];

  /// Produtos que aparecem na lista, já filtrados por categoria e busca.
  List<ProdutoVenda> get produtosFiltrados {
    final termo = termoBusca.value.trim().toLowerCase();
    final categoria = categoriaSelecionada.value;

    return produtos.where((p) {
      final passaCategoria =
          categoria == todasCategorias || p.categoria == categoria;
      final passaBusca = termo.isEmpty || p.nome.toLowerCase().contains(termo);
      return passaCategoria && passaBusca;
    }).toList();
  }

  /// Chamado pelo campo de busca a cada letra digitada.
  void filtrarProdutos() => termoBusca.value = buscaController.text;

  void selecionarCategoria(String categoria) =>
      categoriaSelecionada.value = categoria;

  // ---------------------------------------------------------------------------
  // ITENS ESCOLHIDOS
  // ---------------------------------------------------------------------------

  /// Quantidade escolhida de cada produto: {id do produto: quantidade}.
  final RxMap<int, int> quantidades = <int, int>{}.obs;

  int quantidadeDe(ProdutoVenda produto) => quantidades[produto.id] ?? 0;

  void adicionar(ProdutoVenda produto) {
    final atual = quantidadeDe(produto);
    // Não deixa passar do que existe no estoque escolhido.
    if (atual >= produto.disponivelEm(localEstoque.value)) return;
    quantidades[produto.id] = atual + 1;
  }

  void remover(ProdutoVenda produto) {
    final atual = quantidadeDe(produto);
    if (atual <= 1) {
      quantidades.remove(produto.id);
    } else {
      quantidades[produto.id] = atual - 1;
    }
  }

  /// Soma das quantidades de todos os itens.
  int get totalItens => quantidades.values.fold(0, (soma, q) => soma + q);

  /// Valor total da venda.
  double get total =>
      produtos.fold(0, (soma, p) => soma + p.preco * quantidadeDe(p));

  // ---------------------------------------------------------------------------
  // CLIENTE
  // ---------------------------------------------------------------------------

  final RxList<ClienteVenda> clientes = <ClienteVenda>[].obs;
  final RxBool carregandoClientes = false.obs;
  final RxnString erroClientes = RxnString();

  /// Texto do campo de busca de clientes.
  final TextEditingController buscaClienteController = TextEditingController();
  final RxString termoCliente = ''.obs;

  /// Pontos necessários para o brinde. Nulo = não há brinde cadastrado.
  final RxnInt metaPontos = RxnInt();

  /// Cliente escolhido. Nulo = nenhum escolhido ainda.
  final Rx<ClienteVenda?> clienteSelecionado = Rx<ClienteVenda?>(null);

  /// "Venda sem cliente" marcada?
  final RxBool vendaSemCliente = false.obs;

  /// Conta as buscas, para ignorar uma resposta antiga que chegue depois
  /// de uma mais nova (quem digita rápido dispara várias).
  int _buscaClientesAtual = 0;

  /// Chamado pelo campo de busca a cada letra digitada. A busca no banco
  /// só acontece 400 ms depois da última letra (veja onInit).
  void filtrarClientes() => termoCliente.value = buscaClienteController.text;

  void selecionarCliente(ClienteVenda cliente) {
    clienteSelecionado.value = cliente;
    vendaSemCliente.value = false;
  }

  void selecionarVendaSemCliente() {
    clienteSelecionado.value = null;
    vendaSemCliente.value = true;
  }

  bool estaSelecionado(ClienteVenda cliente) =>
      clienteSelecionado.value?.id == cliente.id;

  /// O cliente já tem pontos para resgatar um brinde?
  bool temBrinde(ClienteVenda cliente) {
    final meta = metaPontos.value;
    return meta != null && cliente.saldoPontos >= meta;
  }

  void cadastrarNovoCliente() {
    // Será feito junto com a correção das funções do banco (passo 6).
  }

  Future<void> carregarClientes() async {
    final buscaId = ++_buscaClientesAtual;
    carregandoClientes.value = true;
    erroClientes.value = null;
    try {
      final resultados = await Future.wait([
        _repository.buscarClientes(termoCliente.value),
        _repository.buscarMetaPontos(),
      ]);
      if (buscaId != _buscaClientesAtual) return; // chegou uma busca mais nova
      clientes.assignAll(resultados[0] as List<ClienteVenda>);
      metaPontos.value = resultados[1] as int?;
    } catch (e) {
      if (buscaId != _buscaClientesAtual) return;
      erroClientes.value = 'Não foi possível carregar os clientes.';
    } finally {
      if (buscaId == _buscaClientesAtual) carregandoClientes.value = false;
    }
  }

  // ---------------------------------------------------------------------------
  // TEXTOS DO RODAPÉ
  // ---------------------------------------------------------------------------

  /// "3 itens" ou, com cliente escolhido, "João · 3 itens".
  String get resumoRodape {
    final itens = totalItens == 1 ? '1 item' : '$totalItens itens';
    final cliente = clienteSelecionado.value;
    return cliente == null ? itens : '${cliente.primeiroNome} · $itens';
  }

  String get totalFormatado => formatarValor(total);

  /// 7.5 → "R$ 7,50"
  String formatarValor(double valor) =>
      'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';

  // ---------------------------------------------------------------------------
  // CICLO DE VIDA
  // ---------------------------------------------------------------------------

  @override
  void onInit() {
    super.onInit();
    carregarProdutos();
    carregarClientes();

    // "debounce" é um recurso do GetX: espera o usuário parar de digitar
    // por 400 ms antes de buscar, em vez de consultar o banco a cada letra.
    debounce(
      termoCliente,
      (_) => carregarClientes(),
      time: const Duration(milliseconds: 400),
    );
  }

  @override
  void onClose() {
    buscaController.dispose();
    buscaClienteController.dispose();
    super.onClose();
  }

  /// Busca os produtos e o modo do usuário no Supabase.
  /// Também é chamado pelo botão "Tentar de novo" se der erro.
  Future<void> carregarProdutos() async {
    carregando.value = true;
    erro.value = null;
    try {
      final resultados = await Future.wait([
        _repository.buscarProdutos(),
        _repository.emModoMao(),
      ]);
      produtos.assignAll(resultados[0] as List<ProdutoVenda>);
      localEstoque.value = (resultados[1] as bool)
          ? LocalEstoque.mao
          : LocalEstoque.estabelecimento;
    } catch (e) {
      erro.value = 'Não foi possível carregar os produtos.';
    } finally {
      carregando.value = false;
    }
  }
}
