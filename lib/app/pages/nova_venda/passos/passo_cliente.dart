import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_bottom_sheet.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_modal.dart';
import 'package:trufapp/app/core/components/app_campo_busca.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

import 'package:trufapp/app/pages/nova_venda/nova_venda_controller.dart';
import 'package:trufapp/app/pages/nova_venda/widgets/cliente_venda_linha.dart';
import 'package:trufapp/app/utils/telefone.dart';

import '../../../core/components/_dialogs/bottomsheets/novo_cliente/bts_novo_cliente.dart';
import '../../../core/models/cliente.dart';

/// Passo "Cliente" da nova venda:
///
///   [ busca ]
///   Venda sem cliente
///   Clientes
///   linha de cliente
///   ─────────────
///   ...
///   (+) Cadastrar novo cliente
class PassoCliente extends StatelessWidget {
  const PassoCliente({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NovaVendaController>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppCampoBusca(
            hintText: 'Buscar por nome ou telefone',
            controller: controller.buscaClienteController,
            onChanged: controller.filtrarClientes,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Obx(
            () => ListView(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 16),
              children: [
                ClienteVendaLinha(
                  titulo: 'Venda sem cliente',
                  subtitulo: 'Não soma pontos',
                  selecionado: controller.vendaSemCliente.value,
                  onTap: controller.selecionarVendaSemCliente,
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(10, 16, 10, 6),
                  child: AppText(
                    text: 'Clientes',
                    fontSize: 13,
                    fontWeight: AppFontsWeight.semiBold,
                    color: AppColors.darkMocha150,
                  ),
                ),
                ..._listaDeClientes(controller),
                _BotaoCadastrarCliente(
                  onTap: () => _abrirCadastroCliente(controller),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Abre o cadastro de cliente que o app já tem, do mesmo jeito que a
  /// tela de Clientes: modal no computador, bottom sheet no celular.
  /// Se um cliente for cadastrado, ele já fica selecionado na venda.
  Future<void> _abrirCadastroCliente(NovaVendaController controller) async {
    // Na venda, o cadastro só devolve o cliente (sem abrir "Informações")
    // e oferece "Usar Fulano" se o telefone já for de alguém.
    const painel = BtsNovoCliente(
      abrirInformacoesAoSalvar: false,
      permitirUsarExistente: true,
    );

    final resultado = Get.width > 600
        ? await Get.dialog(CardModal(filho: painel))
        : await Get.bottomSheet(
            CardBottomSheet(filho: painel),
            isScrollControlled: true,
          );

    // Cadastrou (ou escolheu "Usar Fulano")? Já seleciona.
    // Fechou sem salvar? Nada muda.
    if (resultado is Cliente) controller.aoCadastrarCliente(resultado);
  }

  /// Clientes separados por linhas, ou o estado da lista
  /// (carregando, erro ou vazia).
  List<Widget> _listaDeClientes(NovaVendaController controller) {
    if (controller.carregandoClientes.value && controller.clientes.isEmpty) {
      return const [AppEstadoLista.carregando()];
    }

    if (controller.erroClientes.value != null) {
      return [
        AppEstadoLista.erro(
          mensagem: controller.erroClientes.value!,
          onTentarDeNovo: controller.carregarClientes,
        ),
      ];
    }

    if (controller.clientes.isEmpty) {
      return [
        AppEstadoLista.vazio(
          mensagem: controller.termoCliente.value.trim().isEmpty
              ? 'Nenhum cliente cadastrado'
              : 'Nenhum cliente encontrado',
        ),
      ];
    }

    final linhas = <Widget>[];
    for (final cliente in controller.clientes) {
      if (linhas.isNotEmpty) {
        linhas.add(
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Divider(height: 1, color: AppColors.lightMocha40),
          ),
        );
      }
      linhas.add(
        ClienteVendaLinha(
          titulo: cliente.nome,
          unidade: cliente.unidade,
          subtitulo: cliente.telefone == null
              ? 'Sem telefone'
              : Telefone.formatar(cliente.telefone),
          iniciais: cliente.iniciais,
          pontos: cliente.saldoPontos,
          metaPontos: controller.metaPontos.value,
          temBrinde: controller.temBrinde(cliente),
          selecionado: controller.estaSelecionado(cliente),
          onTap: () => controller.selecionarCliente(cliente),
        ),
      );
    }
    return linhas;
  }
}

/// Linha "(+) Cadastrar novo cliente" no fim da lista.
class _BotaoCadastrarCliente extends StatelessWidget {
  final VoidCallback onTap;

  const _BotaoCadastrarCliente({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lightMocha30,
              ),
              child: const Icon(
                LucideIcons.plus,
                size: 20,
                color: AppColors.darkMocha420,
              ),
            ),
            const AppText(
              text: 'Cadastrar novo cliente',
              fontSize: 16,
              fontWeight: AppFontsWeight.semiBold,
              color: AppColors.darkMocha420,
            ),
          ],
        ),
      ),
    );
  }
}
