import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_bottom_sheet.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_modal.dart';
import 'package:trufapp/app/core/components/_dialogs/bottomsheets/novo_cliente/bts_novo_cliente.dart';
import 'package:trufapp/app/core/components/addButtom.dart';
import 'package:trufapp/app/core/components/app_campo_busca.dart';
import 'package:trufapp/app/core/components/app_chips_filtro.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/cliente_detalhe/cliente_detalhe_page.dart';
import 'package:trufapp/app/pages/clientes/clientes_controller.dart';
import 'package:trufapp/app/pages/clientes/models/filtro_cliente.dart';
import 'package:trufapp/app/pages/clientes/widgets/cliente_card.dart';

/// Aba "Clientes" da home.
///
/// Fica dentro da HomePage (que já tem o topo e a barra de baixo), por
/// isso não tem Scaffold nem AppBar próprios.
///
///   Clientes                              (+)
///   🔍 Buscar nome, apartamento ou telefone
///   (Todos) (A receber) (Brinde) (Sumidos)
///   [card] [card] ...
///
/// O topo rola junto com a lista. O toque no card abre o detalhe.
class ClientesPage extends StatelessWidget {
  const ClientesPage({super.key});

  /// Espaço no fim da lista para ela não ficar atrás da barra de baixo.
  static const _espacoBarra = 130.0;

  @override
  Widget build(BuildContext context) {
    // Aba fixa do app: o controller é criado uma vez e nunca apagado
    // pelo GetX (senão o campo de busca ficaria com o controller de
    // texto descartado).
    final controller = Get.isRegistered<ClientesController>()
        ? Get.find<ClientesController>()
        : Get.put(ClientesController(), permanent: true);

    return RefreshIndicator(
      color: AppColors.darkMocha420,
      onRefresh: controller.carregar,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, _espacoBarra),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AppText(
                text: 'Clientes',
                fontSize: 28,
                fontWeight: AppFontsWeight.bold,
                color: AppColors.darkMocha240,
              ),
              Addbuttom(acao: () => _novoCliente(controller)),
            ],
          ),
          const SizedBox(height: 12),
          // Busca + chips de filtro. Desktop: na mesma linha.
          LayoutBuilder(
            builder: (context, cx) {
              final busca = AppCampoBusca(
                hintText: 'Buscar nome, apartamento ou telefone',
                controller: controller.buscaController,
              );
              final filtros = Obx(
                () => AppChipsFiltro<FiltroCliente>(
                  itens: FiltroCliente.values,
                  selecionado: controller.filtro.value,
                  rotulo: (f) => f.rotulo,
                  onSelecionar: controller.selecionarFiltro,
                  padding: EdgeInsets.zero,
                ),
              );
              if (cx.maxWidth >= 860) {
                return Row(
                  spacing: 12,
                  children: [
                    SizedBox(width: 380, child: busca),
                    Expanded(child: filtros),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [busca, const SizedBox(height: 12), filtros],
              );
            },
          ),
          const SizedBox(height: 14),
          Obx(() {
            if (controller.carregando.value && controller.clientes.isEmpty) {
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

            final lista = controller.clientesFiltrados;
            if (lista.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 40),
                child: AppEstadoLista.vazio(mensagem: controller.mensagemVazia),
              );
            }

            return LayoutBuilder(
              builder: (context, cx) {
                // Desktop: 2 colunas de clientes.
                final colunas = cx.maxWidth >= 860 ? 2 : 1;
                final larguraCard = colunas == 1
                    ? cx.maxWidth
                    : (cx.maxWidth - 10) / 2;
                return Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final cliente in lista)
                  SizedBox(
                    width: larguraCard,
                    child: ClienteCard(
                    cliente: cliente,
                    // No filtro Sumidos, mostra há quantos dias não compra.
                    mostrarUltimaCompra:
                        controller.filtro.value == FiltroCliente.sumidos,
                    // Abre o detalhe; ao voltar, atualiza a lista (o
                    // cliente pode ter comprado, pago ou trocado brinde).
                    onTap: () async {
                      await ClienteDetalhePage.abrir(cliente.id);
                      controller.carregar();
                    },
                  ),
                  ),
              ],
                );
              },
            );
          }),
        ],
      ),
    );
  }

  /// Abre o cadastro (janela em tela larga, painel no celular) e, se um
  /// cliente foi salvo, recarrega a lista.
  Future<void> _novoCliente(ClientesController controller) async {
    // Não abre "Informações do cliente" ao salvar: o detalhe do cliente
    // (Passo 4) substitui aquele painel de exemplo.
    const painel = BtsNovoCliente(abrirInformacoesAoSalvar: false);

    final salvo = Get.width > 600
        ? await Get.dialog(CardModal(filho: painel))
        : await Get.bottomSheet(
            CardBottomSheet(filho: painel),
            isScrollControlled: true,
          );

    if (salvo != null) controller.carregar();
  }
}
