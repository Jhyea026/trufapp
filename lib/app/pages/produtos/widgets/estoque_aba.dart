import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/models/produto_model.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/produtos/paineis/movimentar_estoque_painel.dart';
import 'package:trufapp/app/pages/produtos/produto_extrato_page.dart';
import 'package:trufapp/app/pages/produtos/produtos_controller.dart';
import 'package:trufapp/app/pages/produtos/saida/widgets/vender_na_rua_faixa.dart';

/// Aba Estoque (tela 2 do modelo):
///
///   ┌ 3 com estoque baixo                 ver ┐
///   Trufa Maracujá                [Movimentar]
///   Estab. 12 · Mão 3
///   ─────────────────────────────────────────
///   Toque no produto para ver o extrato
class EstoqueAba extends StatelessWidget {
  final ProdutosController controller;
  const EstoqueAba({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final lista = controller.produtosFiltrados;
    final baixos = controller.qtdEstoqueBaixo;
    final filtrando = controller.soEstoqueBaixo.value;

    return RefreshIndicator(
      color: AppColors.darkMocha420,
      onRefresh: controller.carregarProdutos,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          VenderNaRuaFaixa(controller: controller),
          if (baixos > 0 || filtrando)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Material(
                color: AppColors.lightMocha30,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: controller.alternarEstoqueBaixo,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: AppText(
                            text: baixos == 1
                                ? '1 com estoque baixo'
                                : '$baixos com estoque baixo',
                            fontSize: 14,
                            color: AppColors.darkMocha240,
                          ),
                        ),
                        AppText(
                          text: filtrando ? 'ver todos' : 'ver',
                          fontSize: 14,
                          fontWeight: AppFontsWeight.bold,
                          color: Colors.orange.shade800,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (lista.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: AppEstadoLista.vazio(mensagem: 'Nenhum produto ativo'),
            )
          else ...[
            for (final p in lista) _Linha(produto: p, controller: controller),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: AppText(
                  text: 'Toque no produto para ver o extrato',
                  fontSize: 12,
                  color: AppColors.darkMocha150,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  final Produto produto;
  final ProdutosController controller;
  const _Linha({required this.produto, required this.controller});

  @override
  Widget build(BuildContext context) {
    final p = produto;
    // Cor pelo total (Estabelecimento + mão), igual à tela Início.
    final corCasa = ProdutosController.corEstoque(ProdutosController.totalDe(p));

    return InkWell(
      onTap: () async {
        await Get.to(() => ProdutoExtratoPage(produto: p));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.lightMocha40)),
        ),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  AppText(
                    text: p.nomeCompleto,
                    fontSize: 15,
                    maxLines: 1,
                    fontWeight: AppFontsWeight.semiBold,
                    color: AppColors.darkMocha240,
                  ),
                  Row(
                    children: [
                      AppText(text: 'Estab. ', fontSize: 13, color: AppColors.darkMocha150),
                      AppText(
                        text: '${p.estoqueCasa}',
                        fontSize: 13,
                        fontWeight: corCasa != null ? AppFontsWeight.bold : AppFontsWeight.regular,
                        color: corCasa ?? AppColors.darkMocha150,
                      ),
                      AppText(
                        text: ' · Mão ${p.estoqueRua}',
                        fontSize: 13,
                        color: AppColors.darkMocha150,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            OutlinedButton(
              onPressed: () async {
                if (await MovimentarEstoquePainel.abrir(p)) {
                  controller.carregarProdutos();
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.darkMocha420,
                side: const BorderSide(color: AppColors.darkMocha420),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                visualDensity: VisualDensity.compact,
                shape: const StadiumBorder(),
              ),
              child: const Text(
                'Movimentar',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
