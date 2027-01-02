import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/models/categoria_model.dart';
import 'package:trufapp/app/core/models/produto_model.dart';
import 'package:trufapp/app/pages/produtos/produtos_controller.dart';
import 'package:trufapp/app/services/categoria_service.dart';
import 'package:trufapp/app/services/produto_service.dart';

/// Cadastro e edição de produto.
///
/// O ESTOQUE não é mais alterado aqui: ele muda só pela aba Estoque
/// (Compra/Produção e Perda), pelas funções do banco.
/// O CUSTO é só leitura (calculado pelo banco ou pela estrutura de custo).
class NovoProdutoController extends GetxController {
  final ProdutoService _produtoService = ProdutoService();
  final CategoriaService _categoriaService = CategoriaService();

  final Rxn<Uint8List> imagemProduto = Rxn<Uint8List>();

  String? _nomeArquivoImagem;

  // Imagem que já estava salva no produto
  String? imagemUrlAtual;

  /// O usuário tocou no X e não escolheu outra: salvar sem foto.
  bool fotoRemovida = false;

  final RxBool carregando = false.obs;
  final RxBool carregandoProduto = false.obs;

  final RxList<Categoria> categorias = <Categoria>[].obs;
  final RxBool carregandoCategorias = false.obs;

  final nomeController = TextEditingController();
  final descricaoController = TextEditingController();
  final medidaController = TextEditingController();
  final codigoController = TextEditingController();
  final precoController = TextEditingController();

  /// Unidade da medida (mg, g, kg, ml, L, mm, cm, m, un). Nula = sem medida.
  final RxnString medidaUnidade = RxnString();

  /// Pontos por item (vazio = padrão do negócio). Só com "Conta pontos".
  final pontosGanhosController = TextEditingController();

  /// Meta do brinde em pontos. Só com "Vale como brinde".
  final metaBrindeController = TextEditingController();

  int? categoriaSelecionada;

  /// Lista de categorias aberta embaixo do campo (dropdown do modelo).
  final RxBool categoriaAberta = false.obs;

  void escolherCategoria(int id) {
    categoriaSelecionada = id;
    categoriaAberta.value = false;
    update();
  }

  /// Nome da categoria escolhida (para mostrar no campo).
  String? get nomeCategoria {
    for (final c in categorias) {
      if (c.id == categoriaSelecionada) return c.nome;
    }
    return null;
  }

  final Rx<OrigemProduto> origem = OrigemProduto.fabricado.obs;
  final RxBool contaPontos = true.obs;
  final RxBool valeBrinde = false.obs;
  final RxBool ativo = true.obs;

  /// Custo atual (só leitura).
  double? custo;

  final int? idProdutoEdicao;

  NovoProdutoController({this.idProdutoEdicao});

  @override
  void onInit() {
    super.onInit();
    _inicializar();
  }

  Future<void> _inicializar() async {
    await _carregarCategorias();
    if (idProdutoEdicao != null) {
      await carregarProdutoParaEdicao();
    }
  }

  Future<void> _carregarCategorias() async {
    try {
      carregandoCategorias.value = true;
      final lista = await _categoriaService.listarCategorias();
      categorias.assignAll(lista);
    } catch (e) {
      Get.snackbar('Erro', 'Não foi possível carregar as categorias: $e');
    } finally {
      carregandoCategorias.value = false;
    }
  }

  Future<void> carregarProdutoParaEdicao() async {
    if (idProdutoEdicao == null) return;

    try {
      carregandoProduto.value = true;

      final produto = await _produtoService.buscarProdutoPorId(
        idProdutoEdicao!,
      );

      nomeController.text = produto.nome;
      descricaoController.text = produto.descricao ?? '';
      medidaController.text = produto.medidaValor != null
          ? _numero(produto.medidaValor!)
          : '';
      medidaUnidade.value = produto.medidaUnidade;
      codigoController.text = produto.codigo ?? '';
      precoController.text = produto.preco
          .toStringAsFixed(2)
          .replaceAll('.', ',');
      categoriaSelecionada = produto.idCategoria;
      imagemUrlAtual = produto.imagemUrl;

      origem.value = produto.origem;
      custo = produto.custo;
      ativo.value = produto.ativo;

      // pontos_ganhos: 0 = não pontua; nulo = padrão; n = próprio
      contaPontos.value = produto.pontosGanhos != 0;
      pontosGanhosController.text = (produto.pontosGanhos ?? 0) > 0
          ? '${produto.pontosGanhos}'
          : '';

      valeBrinde.value = produto.pontosResgate != null;
      metaBrindeController.text = produto.pontosResgate != null
          ? '${produto.pontosResgate}'
          : '';

      update();
    } catch (e) {
      Get.snackbar(
        'Erro',
        'Não foi possível carregar o produto: $e',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      carregandoProduto.value = false;
      update();
    }
  }

  /// Medida é opcional: só vale com número maior que zero E unidade
  /// escolhida. Vazio, zero ou unidade em branco = produto sem medida.
  double? get _medidaValor {
    final v = double.tryParse(
      medidaController.text.trim().replaceAll(',', '.'),
    );
    if (v == null || v <= 0 || medidaUnidade.value == null) return null;
    return v;
  }

  static String? _textoOuNulo(String t) {
    final v = t.trim();
    return v.isEmpty ? null : v;
  }

  static String _numero(double v) => v == v.roundToDouble()
      ? v.toInt().toString()
      : v.toString().replaceAll('.', ',');

  void definirImagem(Uint8List? bytes, String? nomeArquivo) {
    imagemProduto.value = bytes;
    _nomeArquivoImagem = nomeArquivo;
    // bytes nulo = tocou no X; com foto nova, não é remoção
    fotoRemovida = bytes == null;
    update();
  }

  List<String> _validarCampos() {
    final erros = <String>[];

    if (nomeController.text.trim().isEmpty) {
      erros.add('Informe o nome do produto');
    }
    if (categoriaSelecionada == null) {
      erros.add('Selecione uma categoria');
    }
    final preco = double.tryParse(precoController.text.replaceAll(',', '.'));
    if (preco == null || preco <= 0) {
      erros.add('Informe um preço válido');
    }
    if (contaPontos.value && pontosGanhosController.text.trim().isNotEmpty) {
      final p = int.tryParse(pontosGanhosController.text.trim());
      if (p == null || p <= 0)
        erros.add('Pontos por item: use um número maior que zero');
    }
    if (valeBrinde.value) {
      final m = int.tryParse(metaBrindeController.text.trim());
      if (m == null || m <= 0) erros.add('Informe a meta do brinde em pontos');
    }
    return erros;
  }

  Future<void> salvarComValidacao() async {
    final erros = _validarCampos();

    if (erros.isNotEmpty) {
      Get.snackbar(
        'Corrija os campos',
        erros.join('\n'),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        duration: const Duration(seconds: 4),
      );
      return;
    }

    await salvar();
  }

  Future<void> salvar() async {
    try {
      carregando.value = true;

      String? urlImagem;
      final trocouFoto = imagemProduto.value != null;

      if (trocouFoto) {
        urlImagem = await _produtoService.uploadImagem(
          imagemProduto.value!,
          nomeArquivo: _nomeArquivoImagem ?? 'produto.jpg',
        );
      } else if (fotoRemovida) {
        // tocou no X: o produto fica sem foto
        urlImagem = null;
      } else {
        // mantém a imagem já existente se o usuário não trocou nenhuma nova
        urlImagem = imagemUrlAtual;
      }

      // Pontos: "Conta pontos" desligado = 0; ligado e vazio = padrão (null)
      final int? pontosGanhos = !contaPontos.value
          ? 0
          : int.tryParse(pontosGanhosController.text.trim());

      await _produtoService.salvarProduto(
        id: idProdutoEdicao,
        nome: nomeController.text.trim(),
        descricao: _textoOuNulo(descricaoController.text),
        medidaValor: _medidaValor,
        medidaUnidade: _medidaValor == null ? null : medidaUnidade.value,
        codigo: _textoOuNulo(codigoController.text),
        idCategoria: categoriaSelecionada,
        preco: double.tryParse(precoController.text.replaceAll(',', '.')) ?? 0,
        imagemUrl: urlImagem,
        removerImagem: fotoRemovida && !trocouFoto,
        origem: origem.value,
        pontosGanhos: pontosGanhos,
        pontosResgate: valeBrinde.value
            ? int.tryParse(metaBrindeController.text.trim())
            : null,
        ativo: ativo.value,
      );

      // Foto trocada: apaga a antiga do Storage para não acumular imagens.
      // Só depois de salvar, para nunca deixar o produto sem foto.
      // Foto removida (X): apaga também do Storage.
      if ((trocouFoto || fotoRemovida) &&
          imagemUrlAtual != null &&
          imagemUrlAtual != urlImagem) {
        await _produtoService.removerImagem(imagemUrlAtual);
      }

      Get.back();

      Get.snackbar(
        'Sucesso',
        idProdutoEdicao == null
            ? 'Produto criado com sucesso!'
            : 'Produto atualizado com sucesso!',
      );

      if (Get.isRegistered<ProdutosController>()) {
        Get.find<ProdutosController>().carregarProdutos();
      }
    } catch (e) {
      final codigoRepetido = e.toString().contains(
        'produto_codigo_por_empresa',
      );
      Get.snackbar(
        'Erro',
        codigoRepetido
            ? 'Esse código já está em outro produto.'
            : 'Não foi possível salvar o produto: $e',
      );
    } finally {
      carregando.value = false;
    }
  }

  @override
  void onClose() {
    nomeController.dispose();
    descricaoController.dispose();
    medidaController.dispose();
    codigoController.dispose();
    precoController.dispose();
    pontosGanhosController.dispose();
    metaBrindeController.dispose();
    super.onClose();
  }
}
