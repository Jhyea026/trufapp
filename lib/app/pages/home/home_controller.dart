import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_bottom_sheet.dart';
import 'package:trufapp/app/core/components/_dialogs/bottomsheets/bts_confirma_logout.dart';
import 'package:trufapp/app/core/models/itens_menu_modelo.dart';
import 'package:trufapp/app/core/routes/pages_routes.dart';
import 'package:trufapp/app/pages/carrinho/carrinho_page.dart';
import 'package:trufapp/app/pages/clientes/clientes_page.dart';
import 'package:trufapp/app/pages/dashboard/dashboard_page.dart';
import 'package:trufapp/app/pages/produtos/produtos_page.dart';
import 'package:trufapp/app/pages/vendas/vendas_pages.dart';

class HomeController extends GetxController {
  RxBool carregando = false.obs;
  RxInt abaSelecionada = 0.obs;

  RxList<ItensMenuModelo> itensMenu = [
    ItensMenuModelo(
      chave: "Home",
      icone: LucideIcons.house,
      tela: DashboardPage(),
    ),
    ItensMenuModelo(
      chave: "Vendas",
      icone: LucideIcons.shopping_bag,
      tela: const VendasPages(),
    ),
    ItensMenuModelo(
      chave: "nova_venda",
      icone: LucideIcons.plus,
      tela: const CarrinhoPage(),
    ),
    ItensMenuModelo(
      chave: "Produtos",
      icone: LucideIcons.box,
      tela: const Center(child: ProdutosPage()),
    ),
    // Carrinho tava aqui
    ItensMenuModelo(
      chave: "Clientes",
      icone: LucideIcons.users,
      tela: const ClientesPage(),
    ),
    // Relatório tava aqui
  ].obs;

  void mudarAbas(int index) {
    abaSelecionada.value = index;
    update();
  }

  ItensMenuModelo get itemAtual => itensMenu[abaSelecionada.value];

  void sair() {
    Get.bottomSheet(
      CardBottomSheet(filho: BtsConfirmaLogout()),
      isScrollControlled: true,
    );
    // Get.offAllNamed(Routes.initial);
  }

  void mudarAmbiente() {
    Get.offAllNamed(Routes.selectBox);
  }
}
