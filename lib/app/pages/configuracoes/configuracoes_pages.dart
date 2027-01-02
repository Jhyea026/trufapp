import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_bottom_sheet.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_modal.dart';
import 'package:trufapp/app/core/components/_dialogs/bottomsheets/bts_confirma_logout.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/configuracoes/categorias/categorias_page.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_controller.dart';
import 'package:trufapp/app/pages/configuracoes/conta/meus_dados_page.dart';
import 'package:trufapp/app/pages/configuracoes/conta/trocar_senha_page.dart';
import 'package:trufapp/app/pages/configuracoes/empresa/dados_empresa_page.dart';
import 'package:trufapp/app/pages/configuracoes/negocio/cliente_comprovante_page.dart';
import 'package:trufapp/app/pages/configuracoes/negocio/estoque_config_page.dart';
import 'package:trufapp/app/pages/configuracoes/negocio/fidelidade_page.dart';
import 'package:trufapp/app/pages/configuracoes/negocio/pagamento_page.dart';
import 'package:trufapp/app/pages/configuracoes/negocio/venda_rua_config_page.dart';
import 'package:trufapp/app/pages/configuracoes/usuarios/usuarios_page.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';

/// Tela 1 · Configurações (aberta pelo avatar do topo da Home):
///
///   ▓▓▓▓▓ (foto) João Henrique · joao@email.com · TrufApp Teste · [Admin] ▓▓▓▓▓
///   ┌ Meus dados › · Trocar senha › · Esconder valores ◯ ┐
///   NEGÓCIO (só admin)
///   ┌ Dados da empresa › · Usuários (1) › · Venda na rua › · Categorias (3) › · Estoque › ┐
///   ┌ Pagamento 0% · 0% › · Fidelidade Ligada › · Cliente e comprovante › ┐
///   [ Sair da conta ]
///   TrufApp · versão 1.0
class ConfiguracoesPages extends StatefulWidget {
  const ConfiguracoesPages({super.key});

  @override
  State<ConfiguracoesPages> createState() => _ConfiguracoesPagesState();
}

class _ConfiguracoesPagesState extends State<ConfiguracoesPages> {
  static const _tag = 'configuracoes';
  late final ConfiguracoesController c;

  @override
  void initState() {
    super.initState();
    c = Get.put(ConfiguracoesController(), tag: _tag);
  }

  @override
  void dispose() {
    Get.delete<ConfiguracoesController>(tag: _tag);
    super.dispose();
  }

  /// Abre uma tela e, ao voltar, atualiza os números.
  Future<void> _abrir(Widget Function() tela) async {
    await Get.to(tela);
    c.carregar();
  }

  void _sair() {
    // Celular: sobe de baixo. Tela larga: janela no meio.
    if (Get.width > 600) {
      Get.dialog(CardModal(filho: BtsConfirmaLogout()));
    } else {
      Get.bottomSheet(CardBottomSheet(filho: BtsConfirmaLogout()), isScrollControlled: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lido aqui fora: dentro do Obx o Flutter não deixa usar o context da
    // tela (dava a tela vermelha "Assertion failed ... ancestor").
    final topo = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.lightMocha10,
      body: Obx(() {
        final p = c.sessao.perfil.value;
        final admin = p?.isAdmin ?? false;
        final cfg = c.config.value;

        return RefreshIndicator(
          color: AppColors.darkMocha420,
          onRefresh: c.carregar,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // CABEÇALHO MARROM
              Container(
                color: AppColors.darkMocha410,
                padding: EdgeInsets.fromLTRB(8, topo + 4, 8, 34),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(LucideIcons.arrow_left, color: AppColors.lightMocha10),
                      ),
                    ),
                    AvatarUsuario(
                      nome: p?.nome ?? '',
                      fotoUrl: p?.fotoUrl,
                      tamanho: 80,
                      corFundo: AppColors.darkMocha460,
                      aoTocar: () => _abrir(() => const MeusDadosPage()),
                    ),
                    const SizedBox(height: 10),
                    AppText(
                      text: p?.nome ?? '',
                      fontSize: 19,
                      fontWeight: AppFontsWeight.bold,
                      color: AppColors.lightMocha10,
                    ),
                    const SizedBox(height: 2),
                    AppText(
                      // "joao@email.com · TrufApp Teste"
                      text: [
                        p?.email ?? '',
                        if ((c.sessao.nomeEmpresa.value ?? '').isNotEmpty) c.sessao.nomeEmpresa.value!,
                      ].where((t) => t.isNotEmpty).join(' · '),
                      fontSize: 13,
                      color: AppColors.lightMocha30,
                    ),
                    if (admin) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.lightMocha30,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: AppText(
                          text: 'Admin',
                          fontSize: 12,
                          fontWeight: AppFontsWeight.semiBold,
                          color: AppColors.darkMocha420,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              Transform.translate(
                offset: const Offset(0, -18),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ConfigCartao(
                            claro: true,
                            children: [
                              ConfigItem(
                                icone: LucideIcons.user,
                                texto: 'Meus dados',
                                onTap: () => _abrir(() => const MeusDadosPage()),
                              ),
                              ConfigItem(
                                icone: LucideIcons.lock,
                                texto: 'Trocar senha',
                                onTap: () => _abrir(() => const TrocarSenhaPage()),
                              ),
                              ConfigChave(
                                texto: 'Esconder valores',
                                apoio: 'ao abrir o Início',
                                valor: p?.esconderValores ?? false,
                                onChanged: c.salvandoOlho.value ? null : c.alterarEsconderValores,
                              ),
                            ],
                          ),

                          if (admin) ...[
                            const ConfigSecao('Negócio'),
                            ConfigCartao(
                              children: [
                                ConfigItem(
                                  icone: LucideIcons.store,
                                  texto: 'Dados da empresa',
                                  apoio: c.sessao.nomeEmpresa.value,
                                  onTap: () => _abrir(() => const DadosEmpresaPage()),
                                ),
                                ConfigItem(
                                  icone: LucideIcons.users,
                                  texto: 'Usuários',
                                  badge: c.aguardando.value,
                                  onTap: () => _abrir(() => const UsuariosPage()),
                                ),
                                ConfigItem(
                                  icone: LucideIcons.footprints,
                                  texto: 'Venda na rua',
                                  apoio: c.naRua.value > 0 ? '${c.naRua.value} na rua' : null,
                                  onTap: () => _abrir(() => const VendaRuaConfigPage()),
                                ),
                                ConfigItem(
                                  icone: LucideIcons.tag,
                                  texto: 'Categorias',
                                  apoio: '${c.categorias.value}',
                                  onTap: () => _abrir(() => const CategoriasPage()),
                                ),
                                ConfigItem(
                                  icone: LucideIcons.package,
                                  texto: 'Estoque',
                                  apoio: 'Alerta com ${cfg.estoqueAlerta} ou menos',
                                  onTap: () => _abrir(() => const EstoqueConfigPage()),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ConfigCartao(
                              children: [
                                ConfigItem(
                                  icone: LucideIcons.credit_card,
                                  texto: 'Pagamento',
                                  apoio: 'Crédito ${textoNumero(cfg.taxaCredito)}% · Débito ${textoNumero(cfg.taxaDebito)}%',
                                  onTap: () => _abrir(() => const PagamentoPage()),
                                ),
                                ConfigItem(
                                  icone: LucideIcons.star,
                                  texto: 'Fidelidade',
                                  apoio: cfg.fidelidadeAtiva ? 'Ligada' : 'Desligada',
                                  onTap: () => _abrir(() => const FidelidadePage()),
                                ),
                                ConfigItem(
                                  icone: LucideIcons.receipt,
                                  texto: 'Cliente e comprovante',
                                  onTap: () => _abrir(() => const ClienteComprovantePage()),
                                ),
                              ],
                            ),
                          ],

                          const SizedBox(height: 24),
                          OutlinedButton.icon(
                            onPressed: _sair,
                            icon: const Icon(LucideIcons.log_out, size: 18),
                            label: const Text(
                              'Sair da conta',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red.shade700,
                              side: BorderSide(color: Colors.red.shade700),
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Center(
                            child: AppText(
                              text: 'TrufApp · versão 1.0',
                              fontSize: 12,
                              color: AppColors.darkMocha150,
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
