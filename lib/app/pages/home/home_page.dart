import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/custom_icon_button_navigation.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_pages.dart';
import 'package:trufapp/app/pages/home/home_controller.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';
import 'package:trufapp/app/pages/nova_venda/nova_venda.dart';
import 'package:trufapp/app/services/auth/auth_controller.dart';

class HomePage extends StatelessWidget {
  // late navigationController homeController;
  const HomePage({super.key});

  // Chave do item do itensMenu que vira o botão central "Nova venda".
  // Ajuste para a chave usada no HomeController.
  static const String _chaveNovaVenda = 'nova_venda';

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      init: HomeController(),
      builder: (homeController) {
        final isConfig = homeController.itemAtual.chave == "configuracoes";
        return LayoutBuilder(
          builder: (context, constraints) {
            return Get.width < 600
                ? _buildMobile(isConfig, homeController)
                : _buildDesktop(isConfig, homeController);
          },
        );
      },
    );
  }

  Widget _buildMobile(bool isConfig, HomeController homeController) {
    return Scaffold(
      backgroundColor: AppColors.lightMocha10,
      appBar: isConfig
          ? null
          : AppBar(
              toolbarHeight: 70,
              systemOverlayStyle: SystemUiOverlayStyle(
                statusBarColor: AppColors.darkMocha410,
              ),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(10),
                ),
              ),
              titleSpacing: 0,
              title: Padding(
                padding: const EdgeInsets.only(left: 12, right: 12),
                child: Row(
                  children: [
                    const _AvatarTopo(),
                    const Spacer(),
                    Row(
                      spacing: 24,
                      children: [
                        //Vai aparecer quando tiver algo no carrinho
                        // InkWell(
                        //   onTap: homeController.mudarAmbiente,
                        //   child: const Icon(
                        //     LucideIcons.shopping_cart,
                        //     color: Colors.white,
                        //   ),
                        // ),
                      ],
                    ),
                  ],
                ),
              ),
              backgroundColor: AppColors.darkMocha410,
            ),
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Row(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 600),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.98,
                          end: 1.0,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    child: homeController
                        .itensMenu[homeController.abaSelecionada.value]
                        .tela,
                  ),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBarraMobile(homeController),
          ),
        ],
      ),
    );
  }

  Widget _buildBarraMobile(HomeController homeController) {
    const alturaBarra = 80.0;
    const tamanhoBotao = 62.0; // círculo escuro
    const anel = 5.0; // anel claro em volta
    const elevacao = 26.0; // quanto o botão passa acima da barra
    const diametroTotal = tamanhoBotao + anel * 2;

    final itens = homeController.itensMenu;
    final indiceNovaVenda = itens.indexWhere(
      (item) => item.chave == _chaveNovaVenda,
    );

    Widget botaoAba(int index) {
      return CustomIconButtonNavigation(
        onTap: () => homeController.mudarAbas(index),
        icone: itens[index].icone,
        corIcone: homeController.abaSelecionada.value == index
            ? AppColors.darkMocha410
            : Colors.white,
        cor: homeController.abaSelecionada.value == index
            ? Colors.white
            : Colors.transparent,
      );
    }

    const decoracaoBarra = BoxDecoration(
      color: AppColors.darkMocha410,
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(10),
        topRight: Radius.circular(10),
      ),
    );

    // Se a chave não existir, mantém a barra como era antes.
    if (indiceNovaVenda == -1) {
      return Row(
        children: [
          Expanded(
            child: Container(
              height: alturaBarra,
              width: Get.width,
              decoration: decoracaoBarra,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(itens.length, botaoAba),
              ),
            ),
          ),
        ],
      );
    }

    // Demais abas, na ordem original, divididas entre os dois lados do botão.
    final demais = [
      for (var i = 0; i < itens.length; i++)
        if (i != indiceNovaVenda) i,
    ];
    final metade = (demais.length / 2).ceil();
    final esquerda = demais.sublist(0, metade);
    final direita = demais.sublist(metade);

    return SizedBox(
      height: alturaBarra + elevacao,
      width: Get.width,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            height: alturaBarra,
            width: Get.width,
            decoration: decoracaoBarra,
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: esquerda.map(botaoAba).toList(),
                  ),
                ),
                const SizedBox(width: diametroTotal + 16),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: direita.map(botaoAba).toList(),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            child: GestureDetector(
              onTap: () => Get.to(() => const NovaVendaPage()),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: diametroTotal,
                    height: diametroTotal,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.darkMocha460,
                      border: Border.all(
                        color: AppColors.lightMocha10,
                        width: anel,
                      ),
                    ),
                    child: const Icon(
                      LucideIcons.plus,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Nova venda',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Desktop e tablet (≥ 600): menu lateral à esquerda e conteúdo à direita.
  /// Com 1000 px ou mais o menu mostra os nomes; abaixo disso, só os ícones.
  /// Nova venda fica em destaque no topo do menu; Configurações vira item.
  Widget _buildDesktop(bool isConfig, HomeController homeController) {
    return Scaffold(
      backgroundColor: AppColors.lightMocha10,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compacto = constraints.maxWidth < 1000;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _MenuLateral(
                homeController: homeController,
                compacto: compacto,
                chaveNovaVenda: _chaveNovaVenda,
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.98, end: 1.0).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  // Conteúdo com largura máxima: não estica até a borda
                  // em telas muito largas.
                  child: Align(
                    key: ValueKey(homeController.abaSelecionada.value),
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1280),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: homeController
                            .itensMenu[homeController.abaSelecionada.value]
                            .tela,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Menu lateral do desktop: empresa, botão Nova venda, abas, Configurações
/// e, no rodapé, a pessoa logada (toque abre Configurações).
class _MenuLateral extends StatelessWidget {
  final HomeController homeController;
  final bool compacto;
  final String chaveNovaVenda;

  const _MenuLateral({
    required this.homeController,
    required this.compacto,
    required this.chaveNovaVenda,
  });

  /// Nome de cada aba pela chave do HomeController.
  static String _rotulo(String chave) {
    const nomes = {
      'inicio': 'Início',
      'home': 'Início',
      'dashboard': 'Início',
      'vendas': 'Vendas',
      'clientes': 'Clientes',
      'produtos': 'Produtos',
      'configuracoes': 'Configurações',
    };
    final n = nomes[chave];
    if (n != null) return n;
    if (chave.isEmpty) return chave;
    return chave[0].toUpperCase() + chave.substring(1).replaceAll('_', ' ');
  }

  Future<void> _abrirConfiguracoes() async {
    await Get.to(() => const ConfiguracoesPages());
    AuthController.to.carregarPerfil();
  }

  @override
  Widget build(BuildContext context) {
    final itens = homeController.itensMenu;
    final largura = compacto ? 84.0 : 220.0;
    final sessao = AuthController.to;

    return Container(
      width: largura,
      margin: const EdgeInsets.fromLTRB(12, 12, 0, 12),
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: compacto ? 10 : 12),
      decoration: BoxDecoration(
        color: AppColors.darkMocha410,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Nome da empresa
          if (!compacto)
            Obx(
              () => Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 14),
                child: Text(
                  sessao.nomeEmpresa.value ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          // Nova venda em destaque
          _BotaoNovaVenda(compacto: compacto),
          const SizedBox(height: 14),
          for (var i = 0; i < itens.length; i++)
            if (itens[i].chave != chaveNovaVenda)
              _ItemMenu(
                icone: itens[i].icone,
                rotulo: _rotulo(itens[i].chave),
                selecionado: homeController.abaSelecionada.value == i,
                compacto: compacto,
                onTap: () => homeController.mudarAbas(i),
              ),
          _ItemMenu(
            icone: LucideIcons.settings,
            rotulo: 'Configurações',
            selecionado: false,
            compacto: compacto,
            onTap: _abrirConfiguracoes,
          ),
          const Spacer(),
          // Pessoa logada
          Obx(() {
            final p = sessao.perfil.value;
            final avatar = AvatarUsuario(
              nome: p?.nome ?? '',
              fotoUrl: p?.fotoUrl,
              tamanho: compacto ? 44 : 40,
              corFundo: AppColors.darkMocha460,
            );
            return Tooltip(
              message: compacto ? (p?.nome ?? '') : '',
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: _abrirConfiguracoes,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: compacto
                      ? Center(child: avatar)
                      : Row(
                          spacing: 10,
                          children: [
                            avatar,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p?.nome ?? '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    (p?.isAdmin ?? false) ? 'Admin' : 'Operador',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.75),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _BotaoNovaVenda extends StatelessWidget {
  final bool compacto;
  const _BotaoNovaVenda({required this.compacto});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: compacto ? 'Nova venda' : '',
      child: Material(
        color: AppColors.lightMocha10,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => Get.to(() => const NovaVendaPage()),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                const Icon(LucideIcons.plus, color: AppColors.darkMocha410, size: 20),
                if (!compacto)
                  const Text(
                    'Nova venda',
                    style: TextStyle(
                      color: AppColors.darkMocha410,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemMenu extends StatelessWidget {
  final IconData icone;
  final String rotulo;
  final bool selecionado;
  final bool compacto;
  final VoidCallback onTap;

  const _ItemMenu({
    required this.icone,
    required this.rotulo,
    required this.selecionado,
    required this.compacto,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cor = selecionado ? AppColors.darkMocha410 : Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Tooltip(
        message: compacto ? rotulo : '',
        child: Material(
          color: selecionado ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: selecionado ? null : onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
              child: Row(
                mainAxisAlignment:
                    compacto ? MainAxisAlignment.center : MainAxisAlignment.start,
                spacing: 12,
                children: [
                  Icon(icone, color: cor, size: 20),
                  if (!compacto)
                    Expanded(
                      child: Text(
                        rotulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: cor,
                          fontSize: 14,
                          fontWeight: selecionado ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Avatar do topo: foto ou iniciais do usuário logado. Toque abre
/// Configurações. (Antes era o "JH" fixo.)
class _AvatarTopo extends StatelessWidget {
  const _AvatarTopo();

  @override
  Widget build(BuildContext context) {
    final sessao = AuthController.to;
    return Obx(() {
      final p = sessao.perfil.value;
      return GestureDetector(
        onTap: () async {
          await Get.to(() => const ConfiguracoesPages());
          sessao.carregarPerfil();
        },
        child: AvatarUsuario(
          nome: p?.nome ?? '',
          fotoUrl: p?.fotoUrl,
          tamanho: 52,
          corFundo: AppColors.darkMocha460,
        ),
      );
    });
  }
}
