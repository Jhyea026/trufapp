import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/models/cliente.dart';
import 'package:trufapp/app/core/models/cliente_venda.dart';
import 'package:trufapp/app/core/models/forma_pagamento.dart';
import 'package:trufapp/app/core/models/produto_venda.dart';
import 'package:trufapp/app/core/models/venda_registrada.dart';
import 'package:trufapp/app/pages/venda_finalizada/venda_finalizada.dart';
import 'package:trufapp/app/services/eventos_venda.dart';
import 'package:trufapp/app/services/nova_venda_service.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Controla o estado da nova venda: passos, produtos, itens escolhidos e total.
class NovaVendaController extends GetxController {
  // ---------------------------------------------------------------------------
  // PASSOS
  // ---------------------------------------------------------------------------

  /// Nomes dos passos, na ordem em que aparecem.
  final List<String> titulosPassos = const ['Produtos', 'Cliente', 'Pagamento'];

  /// Índice do passo atual (0 = Produtos, 1 = Cliente, 2 = Pagamento).
  final RxInt passoAtual = 0.obs;

  bool get primeiroPasso => passoAtual.value == 0;
  bool get ultimoPasso => passoAtual.value == titulosPassos.length - 1;

  /// Texto do botão principal do rodapé.
  String get textoAcao => ultimoPasso ? 'Finalizar' : 'Continuar';

  /// O botão do rodapé fica ativo?
  /// - Produtos: com 1 item ou mais.
  /// - Cliente: com um cliente escolhido ou "Venda sem cliente" marcada.
  /// - Pagamento: com a forma escolhida (e crédito/débito, se for cartão).
  bool get podeAvancar {
    switch (passoAtual.value) {
      case 0:
        return totalItens > 0;
      case 1:
        return clienteSelecionado.value != null || vendaSemCliente.value;
      default:
        return pagamentoCompleto;
    }
  }

  /// Vai para o próximo passo ou, no último, finaliza a venda.
  void avancar() {
    if (!podeAvancar || salvando.value) return;
    if (ultimoPasso) {
      finalizarVenda();
    } else {
      passoAtual.value++;
    }
  }

  /// Volta um passo. No primeiro passo, fecha a página.
  /// Enquanto a venda está sendo salva, não faz nada.
  void voltar() {
    if (salvando.value) return;
    if (primeiroPasso) {
      Get.back();
    } else {
      passoAtual.value--;
    }
  }

  /// Fecha a nova venda sem salvar.
  void cancelar() {
    if (salvando.value) return;
    Get.back();
  }

  // ---------------------------------------------------------------------------
  // SALVAR A VENDA
  // ---------------------------------------------------------------------------

  /// Enquanto grava no banco. Bloqueia botões e o "voltar".
  final RxBool salvando = false.obs;

  /// Grava a venda no banco. Se der certo, vai para a tela de venda
  /// finalizada com o comprovante.
  Future<void> finalizarVenda() async {
    if (salvando.value || !pagamentoCompleto) return; // toque duplo
    final metodo = metodoBanco;
    if (metodo == null) return;

    salvando.value = true;
    try {
      final idAmbiente = await _repository.buscarIdAmbiente(localEstoque.value);
      final cliente = clienteSelecionado.value;

      final idVenda = await _repository.registrarVenda(
        idAmbiente: idAmbiente,
        idCliente: cliente?.id,
        metodo: metodo,
        itens: Map.of(quantidades),
        desconto: desconto.value,
      );

      // Número da venda dentro da empresa (quem dá é o banco). Se a
      // consulta falhar, o comprovante mostra o código interno.
      int? numero;
      try {
        numero = await _repository.buscarNumeroVenda(idVenda);
      } catch (_) {}

      // Saldo de pontos já com os pontos desta venda (quem calcula é o
      // banco). Só com a fidelidade ativa e com cliente. Se a consulta
      // falhar, o comprovante só sai sem a linha de pontos.
      int? saldo;
      if (fidelidadeAtiva.value && cliente != null) {
        try {
          saldo = await _repository.buscarSaldoPontos(cliente.id);
        } catch (_) {}
      }

      final venda = _montarVendaRegistrada(
        idVenda,
        numero: numero,
        saldoPontos: saldo,
      );

      EventosVenda.to.avisar(); // ← nova linha: avisa que as vendas mudaram

      // Troca a nova venda pela tela de venda finalizada. ...
      Get.off(() => VendaFinalizadaPage(venda: venda));
    } on PostgrestException catch (e) {
      _mostrarErro(_mensagemDoBanco(e));
    } catch (_) {
      _mostrarErro('Confira a conexão com a internet e tente de novo.');
    } finally {
      salvando.value = false;
    }
  }

  /// As funções do banco já devolvem mensagens em português
  /// ("Estoque insuficiente: há 6 e a saída é de 8"). Só traduz as
  /// que são técnicas.
  String _mensagemDoBanco(PostgrestException e) {
    final mensagem = e.message;
    if (mensagem.contains('Sem permissão neste ambiente')) {
      return 'Você não tem permissão para vender deste estoque. '
          'Confira se o modo mão está ativado.';
    }
    if (e.code == '42501' || mensagem.contains('row-level security')) {
      return 'Sua conta não tem permissão para registrar vendas.';
    }
    return mensagem;
  }

  void _mostrarErro(String mensagem) {
    Get.snackbar(
      'Não foi possível salvar a venda',
      mensagem,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade50,
      colorText: Colors.red.shade900,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 5),
    );
  }

  /// Junta tudo o que o comprovante precisa, antes de a tela fechar.
  VendaRegistrada _montarVendaRegistrada(
    int idVenda, {
    int? numero,
    int? saldoPontos,
  }) {
    final forma = formaPagamento.value!;
    final tipo = tipoCartao.value;

    return VendaRegistrada(
      id: idVenda,
      numero: numero,
      data: DateTime.now(),
      idCliente: clienteSelecionado.value?.id,
      cliente: clienteSelecionado.value?.nome,
      telefoneCliente: clienteSelecionado.value?.telefone,
      ddiCliente: clienteSelecionado.value?.ddi,
      saldoPontos: saldoPontos,
      metaPontos: saldoPontos == null ? null : metaPontos.value,
      local: localEstoqueTexto,
      formaPagamento: tipo == null
          ? forma.titulo
          : '${forma.titulo} · ${tipo.titulo}',
      pago: forma != FormaPagamento.pendente,
      itens: [
        for (final item in itensEscolhidos)
          ItemRegistrado(
            nome: item.produto.nome,
            quantidade: item.quantidade,
            precoUnitario: item.produto.preco,
          ),
      ],
      subtotal: subtotal,
      desconto: desconto.value,
      total: total,
      taxaValor: taxaValor,
      valorLiquido: valorLiquido,
    );
  }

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
  /// Soma dos itens, antes do desconto.
  double get subtotal =>
      produtos.fold(0, (soma, p) => soma + p.preco * quantidadeDe(p));

  /// Valor que o cliente paga: subtotal menos o desconto.
  double get total =>
      (subtotal - desconto.value).clamp(0, double.infinity).toDouble();

  /// Produtos escolhidos, com a quantidade, para o resumo.
  List<({ProdutoVenda produto, int quantidade})> get itensEscolhidos => [
    for (final p in produtos)
      if (quantidadeDe(p) > 0) (produto: p, quantidade: quantidadeDe(p)),
  ];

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
    // Fiado sempre precisa de cliente: desmarca "Pendente" se estava marcado.
    if (formaPagamento.value == FormaPagamento.pendente) {
      formaPagamento.value = null;
    }
  }

  /// Chamado quando o cadastro devolve um cliente (novo, ou um existente
  /// pelo atalho "Usar Fulano"): limpa a busca, já deixa o cliente
  /// selecionado e recarrega a lista.
  void aoCadastrarCliente(Cliente cliente) {
    final novo = ClienteVenda.fromCliente(cliente);
    buscaClienteController.clear();
    termoCliente.value = '';
    clientes.removeWhere((c) => c.id == novo.id); // evita aparecer 2 vezes
    clientes.insert(0, novo); // aparece na hora, antes de recarregar
    selecionarCliente(novo);
    carregarClientes();
  }

  bool estaSelecionado(ClienteVenda cliente) =>
      clienteSelecionado.value?.id == cliente.id;

  /// O cliente já tem pontos para resgatar um brinde?
  bool temBrinde(ClienteVenda cliente) {
    final meta = metaPontos.value;
    return meta != null && cliente.saldoPontos >= meta;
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
  // PAGAMENTO
  // ---------------------------------------------------------------------------

  final Rx<FormaPagamento?> formaPagamento = Rx<FormaPagamento?>(null);

  /// Só vale quando a forma é cartão. Nulo = ainda não escolheu.
  final Rx<TipoCartao?> tipoCartao = Rx<TipoCartao?>(null);

  /// Desconto em reais, digitado no campo de desconto.
  final TextEditingController descontoController = TextEditingController();
  final RxDouble desconto = 0.0.obs;

  /// Taxas da maquininha (%), lidas da configuração do negócio.
  final RxDouble taxaCredito = 0.0.obs;
  final RxDouble taxaDebito = 0.0.obs;

  /// Programa de pontos ligado? Lido da configuração do negócio.
  final RxBool fidelidadeAtiva = false.obs;

  /// "Pendente" só pode ser escolhido com cliente (regra do banco).
  bool get pendentePermitido => clienteSelecionado.value != null;

  void selecionarFormaPagamento(FormaPagamento forma) {
    if (forma == FormaPagamento.pendente && !pendentePermitido) return;
    formaPagamento.value = forma;
    if (forma != FormaPagamento.cartao) tipoCartao.value = null;
  }

  void selecionarTipoCartao(TipoCartao tipo) => tipoCartao.value = tipo;

  /// Forma escolhida e, se for cartão, crédito ou débito também.
  bool get pagamentoCompleto {
    final forma = formaPagamento.value;
    if (forma == null) return false;
    if (forma == FormaPagamento.cartao) return tipoCartao.value != null;
    if (forma == FormaPagamento.pendente) return pendentePermitido;
    return true;
  }

  /// Chamado a cada tecla no campo de desconto (que usa a máscara de
  /// dinheiro). Se passar do subtotal, o campo volta para o subtotal.
  void atualizarDesconto() {
    final valor = Moeda.paraValor(descontoController.text);
    if (valor > subtotal) {
      final texto = Moeda.formatar(subtotal, simbolo: false);
      descontoController.value = TextEditingValue(
        text: texto,
        selection: TextSelection.collapsed(offset: texto.length),
      );
      desconto.value = subtotal;
    } else {
      desconto.value = valor;
    }
  }

  bool get temDesconto => desconto.value > 0;

  /// Valor que vai para o banco no campo "metodo".
  String? get metodoBanco => switch (formaPagamento.value) {
    FormaPagamento.pix => 'pix',
    FormaPagamento.dinheiro => 'dinheiro',
    FormaPagamento.pendente => 'pendente',
    FormaPagamento.cartao => switch (tipoCartao.value) {
      TipoCartao.credito => 'credito',
      TipoCartao.debito => 'debito',
      null => null,
    },
    null => null,
  };

  /// Taxa (%) que se aplica à forma escolhida. Só cartão tem taxa.
  double get taxaPercentual => switch (metodoBanco) {
    'credito' => taxaCredito.value,
    'debito' => taxaDebito.value,
    _ => 0,
  };

  /// Estimativa da taxa e do líquido, só para mostrar na tela.
  /// O valor oficial é calculado e gravado pelo banco.
  double get taxaValor => (total * taxaPercentual / 100 * 100).round() / 100;
  double get valorLiquido => total - taxaValor;

  /// "Estabelecimento" ou "Na mão", para o resumo.
  String get localEstoqueTexto =>
      localEstoque.value == LocalEstoque.mao ? 'Na mão' : 'Estabelecimento';

  Future<void> _carregarConfiguracao() async {
    try {
      final config = await _repository.buscarConfiguracao();
      taxaCredito.value = config.credito;
      taxaDebito.value = config.debito;
      fidelidadeAtiva.value = config.fidelidadeAtiva;
    } catch (_) {
      // Sem a configuração, a tela só não mostra a estimativa da taxa e
      // o comprovante sai sem a linha de pontos. A venda continua certa:
      // quem grava a taxa e os pontos é o banco.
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

  /// 1234.5 → "R$ 1.234,50" (usa o formatador reutilizável Moeda).
  String formatarValor(double valor) => Moeda.formatar(valor);

  // ---------------------------------------------------------------------------
  // CICLO DE VIDA
  // ---------------------------------------------------------------------------

  @override
  void onInit() {
    super.onInit();
    carregarProdutos();
    carregarClientes();
    _carregarConfiguracao();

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
    descontoController.dispose();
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
