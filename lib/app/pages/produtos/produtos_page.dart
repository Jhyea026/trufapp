import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_bottom_sheet.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_modal.dart';
import 'package:trufapp/app/core/components/_dialogs/bottomsheets/novo_produto/bts_novo_produto.dart';
import 'package:trufapp/app/core/components/addButtom.dart';
import 'package:trufapp/app/core/components/app_chip.dart';
import 'package:trufapp/app/core/components/app_segmentos.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/custom_text_field.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/produtos/produtos_controller.dart';
import 'package:trufapp/app/pages/produtos/widgets/estoque_aba.dart';
import 'package:trufapp/app/pages/produtos/widgets/produto_card.dart';

/// Tela Produtos (telas 1 e 2 do modelo):
///
///   Produtos                               (+)
///   [ Produtos | Estoque ]
///   ( Buscar produto )
///   (Todos) (Trufas) (Empadas) ...
///   vitrine de produtos (2 por linha)  |  lista de estoque
class ProdutosPage extends StatelessWidget {
  const ProdutosPage({super.key});

  static void abrirCadastro({int? idProduto}) {
    final filho = BtsNovoProduto(
      editaProduto: idProduto != null,
      idProdutoEdicao: idProduto,
    );
    if (Get.width > 600) {
      // Janela mais larga: o formulário fica em duas colunas.
      Get.dialog(CardModal(largura: 900, filho: filho));
    } else {
      Get.bottomSheet(CardBottomSheet(filho: filho), isScrollControlled: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProdutosController>(
      init: ProdutosController(),
      builder: (controller) {
        final naAbaProdutos = controller.aba.value == AbaProdutos.produtos;

        // Tela larga (desktop): abas na linha do título e busca ao lado das
        // categorias. Celular: tudo empilhado, como antes.
        final largo = MediaQuery.sizeOf(context).width >= 1000;

        final segmentos = AppSegmentos<AbaProdutos>(
          opcoes: const [
            Segmento(AbaProdutos.produtos, 'Produtos'),
            Segmento(AbaProdutos.estoque, 'Estoque'),
          ],
          atual: controller.aba.value,
          onSelecionar: controller.trocarAba,
        );

        return Container(
          padding: EdgeInsets.only(
            left: 12,
            right: 12,
            top: 12,
            bottom: Get.width < 600 ? 80 : 12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    text: 'Produtos',
                    color: AppColors.darkMocha240,
                    fontSize: 28,
                    fontWeight: AppFontsWeight.bold,
                  ),
                  if (largo) ...[
                    const Spacer(),
                    SizedBox(width: 320, child: segmentos),
                    const SizedBox(width: 12),
                  ],
                  if (naAbaProdutos) Addbuttom(acao: () => abrirCadastro()),
                  if (largo && !naAbaProdutos) const SizedBox(width: 48),
                ],
              ),
              if (!largo) segmentos,
              _BuscaECategorias(controller: controller, largo: largo),
              Expanded(
                child: Obx(() {
                  if (controller.carregando.value &&
                      controller.produtos.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.darkMocha420,
                      ),
                    );
                  }

                  if (controller.aba.value == AbaProdutos.estoque) {
                    return EstoqueAba(controller: controller);
                  }

                  final lista = controller.produtosFiltrados;
                  if (lista.isEmpty) return const _Vazio();

                  // Vitrine: 2 por linha no celular, 3 ou 4 em telas largas.
                  return LayoutBuilder(
                    builder: (context, limites) {
                      final largura = limites.maxWidth;
                      // 2 no celular, 3 no tablet; no desktop cabe um card
                      // a cada ~210 px (4 a 6 por linha).
                      final colunas = largura < 600
                          ? 2
                          : largura < 900
                              ? 3
                              : (largura / 210).floor().clamp(4, 6);
                      return RefreshIndicator(
                        color: AppColors.darkMocha420,
                        onRefresh: controller.carregarProdutos,
                        child: MasonryGridView.count(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 12),
                          crossAxisCount: colunas,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          itemCount: lista.length,
                          itemBuilder: (_, i) => ProdutoCard(
                            produto: lista[i],
                            onTap: () => abrirCadastro(idProduto: lista[i].id),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Busca de produto + chips de categoria. Desktop: lado a lado.
class _BuscaECategorias extends StatelessWidget {
  final ProdutosController controller;
  final bool largo;
  const _BuscaECategorias({required this.controller, required this.largo});

  @override
  Widget build(BuildContext context) {
    final busca = CustomTextField(
      hintText: 'Buscar produto',
      controller: controller.buscaController,
      prefixBuilder: (foco) => Icon(
        LucideIcons.search,
        size: 18,
        color: foco ? AppColors.darkMocha410 : AppColors.darkMocha150,
      ),
      mostrarLimpar: true,
      textColor: AppColors.darkMocha410,
      borderColor: AppColors.darkMocha180,
      focusBorderColor: AppColors.darkMocha410,
      colorHint: AppColors.darkMocha150,
      cursorColor: AppColors.darkMocha410,
      borderRadius: BorderRadius.circular(20),
      onChanged: () => controller.buscar(controller.buscaController.text),
    );
    final chips = controller.categorias.isEmpty
        ? null
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                AppChip(
                  texto: 'Todos',
                  selecionado: controller.categoria.value == null,
                  onTap: () => controller.escolherCategoria(null),
                ),
                for (final c in controller.categorias)
                  AppChip(
                    texto: c,
                    selecionado: controller.categoria.value == c,
                    onTap: () => controller.escolherCategoria(c),
                  ),
              ],
            ),
          );
    if (largo) {
      return Row(
        spacing: 12,
        children: [
          SizedBox(width: 360, child: busca),
          if (chips != null) Expanded(child: chips),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [busca, if (chips != null) chips],
    );
  }
}

class _Vazio extends StatelessWidget {
  const _Vazio();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            LucideIcons.package_open,
            size: 48,
            color: AppColors.darkMocha150,
          ),
          const SizedBox(height: 12),
          AppText(
            text: 'Nenhum produto encontrado',
            color: AppColors.darkMocha150,
            fontSize: 16,
          ),
        ],
      ),
    );
  }
}
