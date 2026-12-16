import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/models/cliente_venda.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/pages/nova_venda/nova_venda_controller.dart';
import 'package:trufapp/app/pages/nova_venda/passos/passo_cliente.dart';
import 'package:trufapp/app/pages/nova_venda/passos/passo_pagamento.dart';
import 'package:trufapp/app/pages/nova_venda/passos/passo_produtos.dart';
import 'package:trufapp/app/pages/nova_venda/widgets/nova_venda_cabecalho.dart';
import 'package:trufapp/app/pages/nova_venda/widgets/nova_venda_rodape.dart';

/// Página da nova venda. Ela só monta a estrutura:
/// topo (cabeçalho), meio (passo atual) e rodapé (total + botão).
class NovaVendaPage extends StatelessWidget {
  final ClienteVenda? clienteInicial;
  const NovaVendaPage({super.key, this.clienteInicial});

  @override
  Widget build(BuildContext context) {
    // Cria o controller. O GetX o remove sozinho quando a página fecha.
    final controller = Get.put(NovaVendaController());

    if (clienteInicial != null &&
        controller.clienteSelecionado.value == null &&
        !controller.vendaSemCliente.value) {
      controller.selecionarCliente(clienteInicial!);
    }

    return PopScope(
      // Faz o "voltar" do celular voltar um passo, em vez de fechar a venda.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.voltar();
      },
      child: Scaffold(
        backgroundColor: AppColors.lightMocha10,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // TOPO
              Obx(
                () => NovaVendaCabecalho(
                  etapas: controller.titulosPassos,
                  etapaAtual: controller.passoAtual.value,
                  onVoltar: controller.voltar,
                  onFechar: controller.cancelar,
                ),
              ),

              // MEIO: mostra só o passo atual.
              // O IndexedStack mantém os outros passos vivos, então o que
              // foi escolhido em um passo não se perde ao voltar.
              Expanded(
                child: Obx(
                  () => IndexedStack(
                    index: controller.passoAtual.value,
                    children: const [
                      PassoProdutos(),
                      PassoCliente(),
                      PassoPagamento(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // RODAPÉ
        bottomNavigationBar: Obx(
          () => NovaVendaRodape(
            resumo: controller.resumoRodape,
            total: controller.totalFormatado,
            textoAcao: controller.textoAcao,
            // Nulo deixa o botão cinza e desativado.
            onAcao: controller.podeAvancar ? controller.avancar : null,
            // Enquanto salva: bolinha girando, sem aceitar novo toque.
            carregando: controller.salvando.value,
          ),
        ),
      ),
    );
  }
}
