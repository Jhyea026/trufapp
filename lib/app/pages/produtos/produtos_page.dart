import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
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
///   lista de produtos  |  lista de estoque
class ProdutosPage extends StatelessWidget {
  const ProdutosPage({super.key});

  static void abrirCadastro({int? idProduto}) {
    final filho = BtsNovoProduto(
      editaProduto: idProduto != null,
      idProdutoEdicao: idProduto,
    );
    if (Get.width > 600) {
      Get.dialog(CardModal(filho: filho));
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
                  if (naAbaProdutos) Addbuttom(acao: () => abrirCadastro()),
                ],
              ),
              AppSegmentos<AbaProdutos>(
                opcoes: const [
                  Segmento(AbaProdutos.produtos, 'Produtos'),
                  Segmento(AbaProdutos.estoque, 'Estoque'),
                ],
                atual: controller.aba.value,
                onSelecionar: controller.trocarAba,
              ),
              CustomTextField(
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
                onChanged: () =>
                    controller.buscar(controller.buscaController.text),
              ),
              if (controller.categorias.isNotEmpty)
                SingleChildScrollView(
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
                ),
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

                  return RefreshIndicator(
                    color: AppColors.darkMocha420,
                    onRefresh: controller.carregarProdutos,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: lista.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) => ProdutoCard(
                        produto: lista[i],
                        onTap: () => abrirCadastro(idProduto: lista[i].id),
                      ),
                    ),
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
