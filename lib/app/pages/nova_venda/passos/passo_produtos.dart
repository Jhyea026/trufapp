import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_campo_busca.dart';
import 'package:trufapp/app/core/components/app_chips_filtro.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/pages/nova_venda/nova_venda_controller.dart';
import 'package:trufapp/app/pages/nova_venda/widgets/produto_venda_linha.dart';

class PassoProdutos extends StatelessWidget {
  const PassoProdutos({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NovaVendaController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // BUSCA
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: AppCampoBusca(
            hintText: 'Buscar produto',
            controller: controller.buscaController,
            onChanged: controller.filtrarProdutos,
          ),
        ),
        const SizedBox(height: 12),

        // CATEGORIAS
        Obx(
          () => AppChipsFiltro<String>(
            itens: controller.categorias,
            selecionado: controller.categoriaSelecionada.value,
            rotulo: (categoria) => categoria,
            onSelecionar: controller.selecionarCategoria,
          ),
        ),
        const SizedBox(height: 4),

        // LISTA
        Expanded(
          child: Obx(() {
            if (controller.carregando.value) {
              return const AppEstadoLista.carregando();
            }

            if (controller.erro.value != null) {
              return AppEstadoLista.erro(
                mensagem: controller.erro.value!,
                onTentarDeNovo: controller.carregarProdutos,
              );
            }

            final lista = controller.produtosFiltrados;
            final local = controller.localEstoque.value;
            // Lido aqui para o Obx redesenhar quando uma quantidade mudar.
            controller.quantidades.length;

            if (lista.isEmpty) {
              return const AppEstadoLista.vazio(
                mensagem: 'Nenhum produto encontrado',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              itemCount: lista.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: AppColors.lightMocha40),
              itemBuilder: (_, index) {
                final produto = lista[index];
                return ProdutoVendaLinha(
                  nome: produto.nome,
                  preco: controller.formatarValor(produto.preco),
                  disponivel: produto.disponivelEm(local),
                  quantidade: controller.quantidadeDe(produto),
                  imagem: produto.fotoUrl == null
                      ? null
                      : Image.network(produto.fotoUrl!, fit: BoxFit.cover),
                  onAdicionar: () => controller.adicionar(produto),
                  onRemover: () => controller.remover(produto),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}
