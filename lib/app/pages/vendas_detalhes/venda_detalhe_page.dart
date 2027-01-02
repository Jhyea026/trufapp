import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/app_resumo_card.dart';
import 'package:trufapp/app/core/components/app_status_etiqueta.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/components/botao_secundario.dart';
import 'package:trufapp/app/core/components/selo_unidade.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';
import 'package:trufapp/app/pages/vendas_detalhes/models/venda_detalhe.dart';
import 'package:trufapp/app/pages/vendas_detalhes/venda_detalhe_controller.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';
import 'package:trufapp/app/utils/telefone.dart';

/// Detalhe de uma venda, em tela cheia:
///
///   <  Venda nº 37                    [Pendente]
///   ┌──────────────────────────────────────────┐
///   │                R$ 14,00                   │
///   │  🏪 Saiu do estoque Estabelecimento       │
///   │            Vendido por teste              │
///   └──────────────────────────────────────────┘
///   DATAS     Comprou em / Pago em (ou Cancelada em + motivo)
///   CLIENTE   nome, telefone e pontos
///   ITENS     2x Trufa de Maracujá      R$ 10,00
///   VALORES   total, pagamento, taxa, você recebeu, pontos
///   [ Marcar como pago ]
///   [ Reenviar comprovante ]
///        Cancelar venda
class VendaDetalhePage extends StatefulWidget {
  final int idVenda;

  const VendaDetalhePage({super.key, required this.idVenda});

  /// Abre o detalhe. Termina quando o usuário volta.
  static Future<void> abrir(int idVenda) async {
    await Get.to(() => VendaDetalhePage(idVenda: idVenda));
  }

  @override
  State<VendaDetalhePage> createState() => _VendaDetalhePageState();
}

class _VendaDetalhePageState extends State<VendaDetalhePage> {
  late final VendaDetalheController controller;

  /// Etiqueta do controller: uma por venda, para não misturar caso
  /// existam dois detalhes abertos.
  String get _tag => 'venda_${widget.idVenda}';

  static const _laranja = Color(0xFFC76105);
  static const _verde = Color(0xFF218C4D);
  static const _vermelho = Color(0xFFB3261E);

  @override
  void initState() {
    super.initState();
    // A tela cria o próprio controller ao abrir...
    controller = Get.put(VendaDetalheController(widget.idVenda), tag: _tag);
  }

  @override
  void dispose() {
    // ...e apaga ao fechar.
    Get.delete<VendaDetalheController>(tag: _tag);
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
            child: Obx(() {
          final d = controller.detalhe.value;
          return Column(
            children: [
              _Topo(
                idVenda: widget.idVenda,
                venda: d?.venda,
                onVoltar: () => Get.back(),
              ),
              Expanded(child: _corpo(d)),
            ],
          );
        }),
          ),
        ),
      ),
    );
  }

  Widget _corpo(VendaDetalhe? d) {
    if (controller.carregando.value && d == null) {
      return const AppEstadoLista.carregando();
    }
    if (controller.erro.value != null) {
      return AppEstadoLista.erro(
        mensagem: controller.erro.value!,
        onTentarDeNovo: controller.carregar,
      );
    }
    if (d == null) return const SizedBox.shrink();

    final v = d.venda;

    return RefreshIndicator(
      color: AppColors.darkMocha420,
      onRefresh: controller.carregar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _BlocoValor(venda: v),
          const _Titulo('Datas'),
          AppResumoCard(secoes: [_datas(d)]),
          const _Titulo('Cliente'),
          _BlocoCliente(detalhe: d),
          const _Titulo('Itens'),
          AppResumoCard(secoes: [_itens(d)]),
          const _Titulo('Valores'),
          AppResumoCard(secoes: _valores(d)),
          const SizedBox(height: 20),

          // Ações, conforme a situação da venda.
          if (v.pendente) ...[
            BotaoPrimario(
              texto: 'Marcar como pago',
              expandir: true,
              onPressed: controller.marcarComoPago,
            ),
            const SizedBox(height: 10),
          ],
          if (!v.cancelada) ...[
            BotaoSecundario(
              texto: 'Reenviar comprovante',
              icone: LucideIcons.message_circle,
              expandir: true,
              onPressed: controller.reenviarComprovante,
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: controller.cancelarVenda,
                child: const AppText(
                  text: 'Cancelar venda',
                  fontSize: 15,
                  fontWeight: AppFontsWeight.semiBold,
                  color: _vermelho,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<ResumoLinha> _datas(VendaDetalhe d) {
    final v = d.venda;
    return [
      ResumoLinha('Comprou em', DataHora.formatar(v.criadoEm)),
      if (v.pagoEm != null)
        ResumoLinha('Pago em', DataHora.formatar(v.pagoEm!))
      else if (!v.cancelada)
        const ResumoLinha('Pago em', 'Ainda não pago', corValor: _laranja),
      if (v.cancelada) ...[
        ResumoLinha(
          'Cancelada em',
          DataHora.formatar(v.canceladaEm!),
          corValor: _vermelho,
        ),
        if (d.motivoCancelamento?.isNotEmpty ?? false)
          ResumoLinha('Motivo', d.motivoCancelamento!),
      ],
    ];
  }

  List<ResumoLinha> _itens(VendaDetalhe d) {
    final f = Moeda.formatar;
    if (d.itens.isEmpty) return const [ResumoLinha('Sem itens', '')];
    return [
      for (final item in d.itens)
        item.resgate
            ? ResumoLinha(
                '${item.quantidade}x ${item.nome} (brinde)',
                '${item.pontosGastos} pts',
              )
            : ResumoLinha('${item.quantidade}x ${item.nome}', f(item.total)),
    ];
  }

  List<List<ResumoLinha>> _valores(VendaDetalhe d) {
    final f = Moeda.formatar;
    final v = d.venda;
    final pct = d.taxaPercentual.toStringAsFixed(2).replaceAll('.', ',');
    // Pontos só fazem sentido com cliente e venda não cancelada.
    final mostrarPontos = v.cliente != null && !v.cancelada;

    return [
      [
        if (d.desconto > 0) ...[
          ResumoLinha('Subtotal', f(d.subtotal)),
          ResumoLinha('Desconto', '- ${f(d.desconto)}'),
        ],
        ResumoLinha('Total', f(v.total), destaque: true),
        ResumoLinha('Pagamento', d.formaPagamento),
        // O que entrou de fato: só depois de pago.
        if (v.pago && !v.cancelada) ...[
          if (d.taxaValor > 0)
            ResumoLinha('Taxa do cartão ($pct%)', '- ${f(d.taxaValor)}'),
          ResumoLinha(
            'Você recebeu',
            f(v.valorLiquido ?? v.total),
            corValor: _verde,
          ),
        ],
        if (mostrarPontos && d.pontosPendentes > 0)
          ResumoLinha(
            'Pontos ao pagar',
            '+${d.pontosPendentes} pts',
            corValor: _laranja,
          ),
        if (mostrarPontos && d.pontosGanhos > 0)
          ResumoLinha('Pontos ganhos', '+${d.pontosGanhos} pts'),
        if (mostrarPontos && d.pontosGastos > 0)
          ResumoLinha('Usou em brinde', '-${d.pontosGastos} pts'),
      ],
    ];
  }
}

/// "<  Venda nº 37            [Pendente]"
class _Topo extends StatelessWidget {
  final int idVenda;
  final VendaResumo? venda;
  final VoidCallback onVoltar;

  const _Topo({
    required this.idVenda,
    required this.venda,
    required this.onVoltar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: onVoltar,
            icon: const Icon(
              LucideIcons.chevron_left,
              color: AppColors.darkMocha420,
            ),
          ),
          Expanded(
            child: AppText(
              // Enquanto carrega, ainda não sabe o número da empresa.
              text: venda == null ? 'Venda' : 'Venda nº ${venda!.numeroExibir}',
              fontSize: 22,
              fontWeight: AppFontsWeight.bold,
              color: AppColors.darkMocha240,
            ),
          ),
          if (venda != null) _etiquetaStatus(venda!),
        ],
      ),
    );
  }

  Widget _etiquetaStatus(VendaResumo venda) {
    if (venda.cancelada) {
      return const AppStatusEtiqueta(
        texto: 'Cancelada',
        tipo: StatusTipo.neutro,
        icone: LucideIcons.x,
      );
    }
    if (venda.pendente) {
      return const AppStatusEtiqueta(
        texto: 'Pendente',
        tipo: StatusTipo.alerta,
        icone: LucideIcons.clock,
      );
    }
    return AppStatusEtiqueta(
      texto: venda.metodoTexto,
      tipo: StatusTipo.sucesso,
      icone: LucideIcons.check,
    );
  }
}

/// Caixa clara padrão dos blocos (mesmo visual do AppResumoCard).
BoxDecoration get _caixa => BoxDecoration(
  color: AppColors.lightMocha30,
  borderRadius: BorderRadius.circular(14),
  border: Border.all(color: AppColors.darkMocha450),
);

/// Bloco do topo: valor, de onde saiu e quem vendeu.
class _BlocoValor extends StatelessWidget {
  final VendaResumo venda;

  const _BlocoValor({required this.venda});

  @override
  Widget build(BuildContext context) {
    final mao = venda.local == LocalVenda.mao;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: _caixa,
      child: Column(
        spacing: 4,
        children: [
          Text(
            Moeda.formatar(venda.total),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: venda.cancelada
                  ? AppColors.darkMocha150
                  : AppColors.darkMocha240,
              decoration: venda.cancelada ? TextDecoration.lineThrough : null,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 5,
            children: [
              Icon(
                mao ? LucideIcons.hand : LucideIcons.store,
                size: 15,
                color: AppColors.darkMocha150,
              ),
              const AppText(
                text: 'Saiu do estoque',
                fontSize: 13,
                color: AppColors.darkMocha150,
              ),
              AppText(
                text: mao ? 'Na mão' : 'Estabelecimento',
                fontSize: 13,
                fontWeight: AppFontsWeight.semiBold,
                color: AppColors.darkMocha240,
              ),
            ],
          ),
          if (venda.vendedor != null)
            AppText(
              text: 'Vendido por ${venda.vendedor}',
              fontSize: 13,
              color: AppColors.darkMocha150,
            ),
        ],
      ),
    );
  }
}

/// Bloco do cliente: nome e telefone à esquerda, pontos à direita.
class _BlocoCliente extends StatelessWidget {
  final VendaDetalhe detalhe;

  const _BlocoCliente({required this.detalhe});

  @override
  Widget build(BuildContext context) {
    final v = detalhe.venda;
    final telefone = v.clienteTelefone;
    final saldo = detalhe.saldoPontos;
    final meta = detalhe.metaPontos;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _caixa,
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Row(
                  children: [
                    if (v.cliente != null)
                      SeloUnidade(unidade: v.clienteUnidade),
                    Flexible(
                      child: AppText(
                        text: v.cliente ?? 'Venda sem cliente',
                        fontSize: 15,
                        maxLines: 1,
                        fontWeight: AppFontsWeight.semiBold,
                        color: v.cliente == null
                            ? AppColors.darkMocha150
                            : AppColors.darkMocha240,
                      ),
                    ),
                  ],
                ),
                if (telefone != null && telefone.isNotEmpty)
                  AppText(
                    text: Telefone.formatar(telefone),
                    fontSize: 13,
                    color: AppColors.darkMocha150,
                  ),
              ],
            ),
          ),
          // Pontos do cliente: só com a fidelidade ligada.
          if (saldo != null)
            AppText(
              text: meta == null ? '$saldo pts' : '$saldo de $meta pts',
              fontSize: 13,
              color: AppColors.darkMocha150,
            ),
        ],
      ),
    );
  }
}

/// Título pequeno de cada bloco ("DATAS", "ITENS"...).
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
