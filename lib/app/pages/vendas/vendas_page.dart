import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_campo_busca.dart';
import 'package:trufapp/app/core/components/app_chips_filtro.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/vendas/models/filtro_pagamento.dart';
import 'package:trufapp/app/pages/vendas/paineis/escolher_datas_painel.dart';
import 'package:trufapp/app/pages/vendas/vendas_controller.dart';
import 'package:trufapp/app/pages/vendas/widget/quadro_resumo.dart';
import 'package:trufapp/app/pages/vendas/widget/seletor_local.dart';
import 'package:trufapp/app/pages/vendas/widget/seletor_periodo.dart';
import 'package:trufapp/app/pages/vendas/widget/venda_card.dart';
import 'package:trufapp/app/pages/vendas_detalhes/venda_detalhe_page.dart';
import 'package:trufapp/app/services/eventos_venda.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Aba "Vendas" da home.
///
/// Fica dentro da HomePage (que já tem o topo marrom e a barra de baixo),
/// por isso não tem Scaffold nem AppBar próprios.
///
///   Vendas
///   (Hoje) (Ontem) (7 dias) (Mês) (📅)
///   [ Todos | Estab. | Mão ]          ← só com o modo mão
///   [Vendido] [Recebido] [A receber]
///   🔍 Buscar cliente, produto ou nº
///   (Todas) (Pagas) (Pendentes) (Pix) (Dinheiro) (Cartão)
///   HOJE · 13/12             R$ 87,50
///   [venda] [venda] ...
///
/// O topo rola junto com a lista, para sobrar espaço para as vendas
/// em telas pequenas.
class VendasPage extends StatelessWidget {
  const VendasPage({super.key});

  /// Espaço no fim da lista para ela não ficar escondida atrás da barra
  /// de navegação (que tem o botão "Nova venda" saltado).
  static const _espacoBarra = 130.0;

  @override
  Widget build(BuildContext context) {
    // A aba some e volta quando o usuário troca de aba: reaproveita o
    // controller se ele já existir, em vez de criar outro.
    // permanent: o GetX nunca apaga este controller sozinho (por ex. ao
    // trocar de rota). Se apagasse, o campo de busca, que usa o
    // TextEditingController dele, ficaria com um controller descartado.
    final controller = Get.isRegistered<VendasController>()
        ? Get.find<VendasController>()
        : Get.put(VendasController(), permanent: true);

    Future<void> abrirCalendario() async {
      final escolhido = await EscolherDatasPainel.abrir(
        diasComVenda: controller.diasComVenda,
        atual: controller.periodo.value,
      );
      if (escolhido != null) controller.selecionarPeriodo(escolhido);
    }

    return RefreshIndicator(
      color: AppColors.darkMocha420,
      onRefresh: controller.carregar,
      child: ListView(
        // Fecha o teclado da busca ao rolar a lista.
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: _espacoBarra),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: AppText(
              text: 'Vendas',
              fontSize: 28,
              fontWeight: AppFontsWeight.bold,
              color: AppColors.darkMocha240,
            ),
          ),

          // Período
          Obx(
            () => SeletorPeriodo(
              atual: controller.periodo.value,
              onSelecionar: controller.selecionarPeriodo,
              onAbrirCalendario: abrirCalendario,
            ),
          ),

          // Local (só com o modo mão) e quadros de totais
          Obx(() {
            final modoMao = controller.modoMao.value;
            final local = controller.local.value;
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                spacing: 10,
                children: [
                  if (modoMao)
                    SeletorLocal(
                      atual: local,
                      onSelecionar: controller.selecionarLocal,
                    ),
                  QuadroResumo(
                    resumo: controller.resumo.value,
                    mostrarDivisao: modoMao && local == null,
                  ),
                ],
              ),
            );
          }),

          // Busca + filtro de pagamento. Desktop: na mesma linha.
          LayoutBuilder(
            builder: (context, cx) {
              final busca = AppCampoBusca(
                hintText: 'Buscar cliente, produto ou nº',
                controller: controller.buscaController,
              );
              Widget filtros(EdgeInsets padding) => Obx(
                () => AppChipsFiltro<FiltroPagamento>(
                  itens: FiltroPagamento.values,
                  selecionado: controller.filtro.value,
                  rotulo: (f) => f.rotulo,
                  onSelecionar: controller.selecionarFiltro,
                  padding: padding,
                ),
              );
              if (cx.maxWidth >= 860) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Row(
                    spacing: 12,
                    children: [
                      SizedBox(width: 380, child: busca),
                      Expanded(child: filtros(EdgeInsets.zero)),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: busca,
                  ),
                  filtros(const EdgeInsets.symmetric(horizontal: 16)),
                ],
              );
            },
          ),

          // Lista
          Obx(() {
            if (controller.carregando.value && controller.vendas.isEmpty) {
              return const SizedBox(
                height: 200,
                child: AppEstadoLista.carregando(),
              );
            }
            if (controller.erro.value != null) {
              return SizedBox(
                height: 260,
                child: AppEstadoLista.erro(
                  mensagem: controller.erro.value!,
                  onTentarDeNovo: controller.carregar,
                ),
              );
            }

            final grupos = controller.grupos;
            if (grupos.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 40),
                child: AppEstadoLista.vazio(mensagem: controller.mensagemVazia),
              );
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: LayoutBuilder(
                builder: (context, cx) {
                  // Desktop: vendas de cada dia em 2 colunas.
                  final colunas = cx.maxWidth >= 860 ? 2 : 1;
                  final larguraCard = colunas == 1
                      ? cx.maxWidth
                      : (cx.maxWidth - 10) / 2;
                  return Column(
                children: [
                  for (final grupo in grupos) ...[
                    _CabecalhoDia(dia: grupo.dia, total: grupo.total),
                    Wrap(
                      spacing: 10,
                      children: [
                    for (final venda in grupo.vendas)
                      Container(
                        width: larguraCard,
                        padding: const EdgeInsets.only(bottom: 8),
                        child: VendaCard(
                          venda: venda,
                          // Se a venda foi paga ou cancelada no detalhe
                          // (o aviso de "vendas mudaram" mudou de valor),
                          // recarrega ao voltar. Garante a lista certa
                          // mesmo se a escuta automática falhar.
                          onTap: () async {
                            final antes = EventosVenda.to.versao.value;
                            await VendaDetalhePage.abrir(venda.id);
                            if (EventosVenda.to.versao.value != antes) {
                              controller.carregar();
                            }
                          },
                          // Botão só aparece nas pendentes.
                          onMarcarPago: () => controller.marcarComoPago(venda),
                        ),
                      ),
                      ],
                    ),
                  ],
                ],
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// "HOJE · 13/12                     R$ 87,50"
class _CabecalhoDia extends StatelessWidget {
  final DateTime dia;
  final double total;

  const _CabecalhoDia({required this.dia, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 12, 2, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText(
            text:
                '${DataHora.rotuloDia(dia).toUpperCase()} · ${DataHora.diaMes(dia)}',
            fontSize: 12,
            fontWeight: AppFontsWeight.semiBold,
            color: AppColors.darkMocha150,
          ),
          AppText(
            text: Moeda.formatar(total),
            fontSize: 13,
            fontWeight: AppFontsWeight.semiBold,
            color: AppColors.darkMocha240,
          ),
        ],
      ),
    );
  }
}
