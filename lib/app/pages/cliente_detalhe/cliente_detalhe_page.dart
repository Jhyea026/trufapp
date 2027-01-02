import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_avatar_iniciais.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/app_resumo_card.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/components/botao_secundario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/cliente_detalhe/cliente_detalhe_controller.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/brinde_retirado.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/venda_aberta.dart';
import 'package:trufapp/app/pages/clientes/models/cliente_resumo.dart';
import 'package:trufapp/app/pages/clientes/widgets/selo_pontos.dart';
import 'package:trufapp/app/services/settings/configuracao_cliente.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';
import 'package:trufapp/app/utils/telefone.dart';

/// Detalhe do cliente, em tela cheia:
///
///   <  Cliente                                   ✎
///   (JH) João Henrique
///        (11) 98765-4321
///        Rua das Flores, 12, Ap 302
///        Cliente desde 03/2026
///   [ WhatsApp ]  [ Nova venda ]
///   PONTOS     12 pontos (🎁 12/10) · último brinde · [ Resgatar brinde ]
///   A RECEBER  R$ 24,00 em 2 vendas (R$ 7,00 na mão)   ← só se houver
///   COMPRAS    compras, total gasto, última compra · [ Ver histórico ]
///
/// O histórico de compras e os brindes retirados abrem em telas próprias.
class ClienteDetalhePage extends StatefulWidget {
  final int idCliente;

  const ClienteDetalhePage({super.key, required this.idCliente});

  /// Abre o detalhe. Termina quando o usuário volta.
  static Future<void> abrir(int idCliente) async {
    await Get.to(() => ClienteDetalhePage(idCliente: idCliente));
  }

  @override
  State<ClienteDetalhePage> createState() => _ClienteDetalhePageState();
}

class _ClienteDetalhePageState extends State<ClienteDetalhePage> {
  late final ClienteDetalheController controller;

  String get _tag => 'cliente_${widget.idCliente}';

  @override
  void initState() {
    super.initState();
    // A tela cria o próprio controller ao abrir e apaga ao fechar.
    controller = Get.put(ClienteDetalheController(widget.idCliente), tag: _tag);
  }

  @override
  void dispose() {
    Get.delete<ClienteDetalheController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightMocha10,
      body: SafeArea(
        // Desktop: conteúdo centralizado com no máximo 900 px.
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              children: [
                _Topo(onVoltar: () => Get.back(), onEditar: controller.editar),
                Expanded(child: Obx(_corpo)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _corpo() {
    final c = controller.cliente.value;
    if (controller.carregando.value && c == null) {
      return const AppEstadoLista.carregando();
    }
    if (controller.erro.value != null && c == null) {
      return AppEstadoLista.erro(
        mensagem: controller.erro.value!,
        onTentarDeNovo: controller.carregar,
      );
    }
    if (c == null) return const SizedBox.shrink();

    return RefreshIndicator(
      color: AppColors.darkMocha420,
      onRefresh: controller.carregar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          _BlocoCliente(cliente: c),
          const SizedBox(height: 12),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: BotaoSecundario(
                  texto: 'WhatsApp',
                  icone: LucideIcons.message_circle,
                  expandir: true,
                  onPressed: (c.telefone ?? '').isEmpty
                      ? null
                      : controller.abrirWhatsApp,
                ),
              ),
              Expanded(
                child: BotaoSecundario(
                  texto: 'Nova venda',
                  icone: LucideIcons.shopping_cart,
                  expandir: true,
                  onPressed: controller.novaVenda,
                ),
              ),
            ],
          ),

          const _Titulo('Pontos'),
          _BlocoPontos(
            cliente: c,
            ultimoBrinde: controller.ultimoBrinde.value,
            onResgatar: controller.resgatarBrinde,
            onVerBrindes: controller.verBrindes,
          ),

          if (controller.emAberto.isNotEmpty) ...[
            const _Titulo('A receber'),
            _BlocoAReceber(
              abertas: controller.emAberto.toList(),
              podeReceber: controller.podeReceber,
              onReceberTudo: controller.receberTudo,
              onCobrar: controller.cobrar,
            ),
          ],

          const _Titulo('Compras'),
          AppResumoCard(
            secoes: [
              [
                ResumoLinha('Compras', '${c.qtdCompras}'),
                ResumoLinha('Total gasto', Moeda.formatar(c.totalGasto)),
                ResumoLinha('Última compra', _ultimaCompra(c)),
              ],
            ],
          ),
          if (c.qtdCompras > 0) ...[
            const SizedBox(height: 10),
            BotaoSecundario(
              texto: 'Ver histórico de compras',
              expandir: true,
              onPressed: controller.verHistorico,
            ),
          ],
        ],
      ),
    );
  }

  String _ultimaCompra(ClienteResumo c) {
    final dias = c.diasSemComprar;
    if (c.ultimaCompra == null || dias == null) return 'Nunca comprou';
    final quando = switch (dias) {
      0 => 'hoje',
      1 => 'ontem',
      _ => 'há $dias dias',
    };
    return '${DataHora.data(c.ultimaCompra!)} · $quando';
  }
}

// =============================================================================
// PEÇAS DA TELA
// =============================================================================

/// "<  Cliente                    ✎"
class _Topo extends StatelessWidget {
  final VoidCallback onVoltar;
  final VoidCallback onEditar;

  const _Topo({required this.onVoltar, required this.onEditar});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: onVoltar,
            icon: const Icon(
              LucideIcons.chevron_left,
              color: AppColors.darkMocha420,
            ),
          ),
          const Expanded(
            child: AppText(
              text: 'Cliente',
              fontSize: 22,
              fontWeight: AppFontsWeight.bold,
              color: AppColors.darkMocha240,
            ),
          ),
          IconButton(
            onPressed: onEditar,
            icon: const Icon(LucideIcons.pencil, color: AppColors.darkMocha420),
          ),
        ],
      ),
    );
  }
}

/// Avatar, nome, telefone, endereço (com o apartamento) e "cliente desde".
class _BlocoCliente extends StatelessWidget {
  final ClienteResumo cliente;

  const _BlocoCliente({required this.cliente});

  @override
  Widget build(BuildContext context) {
    final c = cliente;
    return Obx(() {
      // "Rua das Flores, 12, Ap 302" (o Ap só com a configuração ligada).
      final endereco = [
        c.endereco?.trim(),
        ConfiguracaoCliente.to.textoUnidade(c.unidade),
      ].whereType<String>().where((t) => t.isNotEmpty).join(', ');

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.lightMocha30,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.darkMocha450),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            AppAvatarIniciais(iniciais: c.iniciais, tamanho: 52),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  AppText(
                    text: c.nome,
                    fontSize: 18,
                    fontWeight: AppFontsWeight.bold,
                    color: AppColors.darkMocha240,
                  ),
                  if (c.apelido != null && c.apelido!.trim().isNotEmpty)
                    AppText(
                      text: '"${c.apelido!.trim()}"',
                      fontSize: 13,
                      color: AppColors.darkMocha150,
                    ),
                  if ((c.telefone ?? '').isNotEmpty)
                    AppText(
                      text: Telefone.exibir(c.ddi, c.telefone),
                      fontSize: 14,
                      color: AppColors.darkMocha240,
                    ),
                  if (endereco.isNotEmpty)
                    AppText(
                      text: endereco,
                      fontSize: 14,
                      maxLines: 2,
                      color: AppColors.darkMocha240,
                    ),
                  if (c.criadoEm != null)
                    AppText(
                      text:
                          'Cliente desde ${DataHora.data(c.criadoEm!).substring(3)}',
                      fontSize: 12,
                      color: AppColors.darkMocha150,
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// "12 pontos  (🎁 12/10)" + situação + último brinde + Resgatar brinde.
class _BlocoPontos extends StatelessWidget {
  final ClienteResumo cliente;
  final BrindeRetirado? ultimoBrinde;
  final VoidCallback onResgatar;
  final VoidCallback onVerBrindes;

  const _BlocoPontos({
    required this.cliente,
    required this.ultimoBrinde,
    required this.onResgatar,
    required this.onVerBrindes,
  });

  @override
  Widget build(BuildContext context) {
    final c = cliente;
    final meta = c.metaBrinde;
    final faltam = meta == null ? 0 : meta - c.saldoPontos;
    final situacao = meta == null
        ? 'Nenhum produto vale brinde ainda'
        : c.temBrinde
        ? 'Já pode trocar um brinde'
        : 'Falta${faltam == 1 ? '' : 'm'} $faltam ponto${faltam == 1 ? '' : 's'} para o brinde';
    final ultimo = ultimoBrinde;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightMocha30,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkMocha450),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  text: c.saldoPontos == 1
                      ? '1 ponto'
                      : '${c.saldoPontos} pontos',
                  fontSize: 17,
                  fontWeight: AppFontsWeight.bold,
                  color: AppColors.darkMocha240,
                ),
              ),
              SeloPontos(texto: c.pontosTexto, temBrinde: c.temBrinde),
            ],
          ),
          AppText(text: situacao, fontSize: 13, color: AppColors.darkMocha150),

          // "Último brinde: 1x Controle Pet em 02/12 · ver todos"
          if (ultimo != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Divider(height: 1, color: AppColors.lightMocha40),
            ),
            InkWell(
              onTap: onVerBrindes,
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.darkMocha150,
                  ),
                  children: [
                    const TextSpan(text: 'Último brinde: '),
                    TextSpan(
                      text: ultimo.itens,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkMocha240,
                      ),
                    ),
                    TextSpan(
                      text:
                          ' em ${DataHora.diaMes(ultimo.criadoEm)}'
                          '${ultimo.cancelado ? ' (cancelado)' : ''} · ',
                    ),
                    const TextSpan(
                      text: 'ver todos',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkMocha420,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          if (meta != null) ...[
            const SizedBox(height: 8),
            // Sempre visível; desativado até alcançar a meta.
            BotaoPrimario(
              texto: 'Resgatar brinde',
              expandir: true,
              onPressed: c.temBrinde ? onResgatar : null,
            ),
          ],
        ],
      ),
    );
  }
}

/// Vendas em aberto (linha única, com cadeado nas da mão sem o modo) +
/// total + [ Receber tudo ] [ Cobrar ].
class _BlocoAReceber extends StatelessWidget {
  final List<VendaAberta> abertas;
  final bool podeReceber;
  final VoidCallback onReceberTudo;
  final VoidCallback onCobrar;

  const _BlocoAReceber({
    required this.abertas,
    required this.podeReceber,
    required this.onReceberTudo,
    required this.onCobrar,
  });

  static const _laranja = Color(0xFFC76105);

  @override
  Widget build(BuildContext context) {
    final total = abertas.fold(0.0, (s, v) => s + v.total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.lightMocha30,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _laranja, width: 1.5),
          ),
          child: Column(
            children: [
              for (final v in abertas) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    spacing: 10,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: _laranja,
                          shape: BoxShape.circle,
                        ),
                      ),
                      AppText(
                        text:
                            '${DataHora.diaMes(v.criadoEm)} · ${DataHora.hora(v.criadoEm)}',
                        fontSize: 13,
                        color: AppColors.darkMocha150,
                      ),
                      AppText(
                        text: '#${v.numeroExibir}',
                        fontSize: 14,
                        fontWeight: AppFontsWeight.semiBold,
                        color: AppColors.darkMocha240,
                      ),
                      if (!v.podeAbrir)
                        const Icon(
                          LucideIcons.lock,
                          size: 13,
                          color: AppColors.darkMocha150,
                        ),
                      const Spacer(),
                      AppText(
                        text: Moeda.formatar(v.total),
                        fontSize: 14,
                        fontWeight: AppFontsWeight.semiBold,
                        color: AppColors.darkMocha240,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.lightMocha40),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    const AppText(
                      text: 'Total',
                      fontSize: 15,
                      fontWeight: AppFontsWeight.bold,
                      color: AppColors.darkMocha240,
                    ),
                    const Spacer(),
                    AppText(
                      text: Moeda.formatar(total),
                      fontSize: 16,
                      fontWeight: AppFontsWeight.bold,
                      color: _laranja,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: BotaoPrimario(
                texto: 'Receber tudo',
                expandir: true,
                onPressed: podeReceber ? onReceberTudo : null,
              ),
            ),
            Expanded(
              child: BotaoSecundario(
                texto: 'Cobrar',
                icone: LucideIcons.message_circle,
                expandir: true,
                onPressed: onCobrar,
              ),
            ),
          ],
        ),
        if (!podeReceber)
          const AppText(
            text: 'Estas vendas são da mão: ligue o modo mão para receber.',
            fontSize: 12,
            color: AppColors.darkMocha150,
          ),
      ],
    );
  }
}

/// Título pequeno de cada bloco ("PONTOS", "RESUMO"...).
class _Titulo extends StatelessWidget {
  final String texto;
  const _Titulo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 18, 2, 8),
      child: AppText(
        text: texto.toUpperCase(),
        fontSize: 12,
        fontWeight: AppFontsWeight.semiBold,
        color: AppColors.darkMocha150,
      ),
    );
  }
}
