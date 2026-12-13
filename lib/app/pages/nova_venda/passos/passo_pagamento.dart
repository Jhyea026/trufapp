import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_chips_filtro.dart';
import 'package:trufapp/app/core/components/app_resumo_card.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/custom_text_field.dart';
import 'package:trufapp/app/utils/moeda.dart';
import 'package:trufapp/app/core/models/forma_pagamento.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/nova_venda/nova_venda_controller.dart';
import 'package:trufapp/app/pages/nova_venda/widgets/forma_pagamento_card.dart';

/// Passo "Pagamento" da nova venda:
///
///   Forma de pagamento
///   [Pix]       [Dinheiro]
///   [Cartão]    [Pendente]
///   (Crédito) (Débito)        ← só quando "Cartão" está marcado
///   Desconto           [R$ 0,00]
///   Resumo
///   [cliente, local, itens, desconto, taxa, total]
class PassoPagamento extends StatelessWidget {
  const PassoPagamento({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NovaVendaController>();

    return Obx(
      () => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            const _Titulo('Forma de pagamento'),
            _GradeFormas(controller: controller),
            if (controller.formaPagamento.value == FormaPagamento.cartao)
              _EscolhaCartao(controller: controller),
            _CampoDesconto(
              key: const ValueKey('desconto'),
              controller: controller,
            ),
            const _Titulo('Resumo'),
            AppResumoCard(secoes: _secoesResumo(controller)),
          ],
        ),
      ),
    );
  }

  /// Monta as linhas do resumo a partir do controller.
  List<List<ResumoLinha>> _secoesResumo(NovaVendaController c) {
    final f = c.formatarValor;
    final cliente = c.clienteSelecionado.value;

    return [
      [
        ResumoLinha('Cliente', cliente?.nome ?? 'Sem cliente'),
        ResumoLinha('Saindo de', c.localEstoqueTexto),
      ],
      [
        for (final item in c.itensEscolhidos)
          ResumoLinha(
            '${item.quantidade}x ${item.produto.nome}',
            f(item.produto.preco * item.quantidade),
          ),
      ],
      [
        if (c.desconto.value > 0) ...[
          ResumoLinha('Subtotal', f(c.subtotal)),
          ResumoLinha('Desconto', '- ${f(c.desconto.value)}'),
        ],
        ResumoLinha('Total', f(c.total), destaque: true),
        if (c.taxaPercentual > 0) ...[
          ResumoLinha(
            'Taxa do cartão (${c.taxaPercentual.toStringAsFixed(2).replaceAll('.', ',')}%)',
            '- ${f(c.taxaValor)}',
            corValor: AppColors.secondary500,
          ),
          ResumoLinha('Você recebe', f(c.valorLiquido)),
        ],
      ],
    ];
  }
}

class _Titulo extends StatelessWidget {
  final String texto;

  const _Titulo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: AppText(
        text: texto,
        fontSize: 17,
        fontWeight: AppFontsWeight.bold,
        color: AppColors.darkMocha240,
      ),
    );
  }
}

/// As quatro formas em duas linhas de dois cartões.
class _GradeFormas extends StatelessWidget {
  final NovaVendaController controller;

  const _GradeFormas({required this.controller});

  @override
  Widget build(BuildContext context) {
    final selecionada = controller.formaPagamento.value;

    Widget card(
      FormaPagamento forma,
      IconData icone,
      String subtitulo, {
      bool habilitado = true,
    }) {
      return Expanded(
        child: FormaPagamentoCard(
          icone: icone,
          titulo: forma.titulo,
          subtitulo: subtitulo,
          selecionado: selecionada == forma,
          habilitado: habilitado,
          onTap: () => controller.selecionarFormaPagamento(forma),
        ),
      );
    }

    return Column(
      spacing: 10,
      children: [
        Row(
          spacing: 10,
          children: [
            card(FormaPagamento.pix, LucideIcons.qr_code, 'Recebe na hora'),
            card(FormaPagamento.dinheiro, LucideIcons.banknote, 'Em espécie'),
          ],
        ),
        Row(
          spacing: 10,
          children: [
            card(
              FormaPagamento.cartao,
              LucideIcons.credit_card,
              'Crédito ou débito',
            ),
            card(
              FormaPagamento.pendente,
              LucideIcons.clock,
              controller.pendentePermitido
                  ? 'Receber depois'
                  : 'Escolha um cliente',
              habilitado: controller.pendentePermitido,
            ),
          ],
        ),
      ],
    );
  }
}

/// Crédito ou débito, usando os mesmos chips das categorias.
class _EscolhaCartao extends StatelessWidget {
  final NovaVendaController controller;

  const _EscolhaCartao({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        const AppText(
          text: 'Tipo do cartão',
          fontSize: 14,
          fontWeight: AppFontsWeight.semiBold,
          color: AppColors.darkMocha240,
        ),
        Expanded(
          child: AppChipsFiltro<TipoCartao>(
            itens: TipoCartao.values,
            selecionado: controller.tipoCartao.value,
            rotulo: (tipo) => tipo.titulo,
            onSelecionar: controller.selecionarTipoCartao,
            padding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

/// Linha "Desconto" com um campo pequeno para o valor em reais.
class _CampoDesconto extends StatelessWidget {
  final NovaVendaController controller;

  const _CampoDesconto({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    // Com desconto preenchido, a caixa da linha e o campo ganham
    // borda marrom mais grossa.
    final destaque = controller.temDesconto;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: destaque ? AppColors.darkMocha420 : AppColors.darkMocha140,
          width: destaque ? 2 : 1,
        ),
      ),
      child: Row(
        spacing: 10,
        children: [
          const Icon(LucideIcons.tag, size: 20, color: AppColors.darkMocha420),
          const Expanded(
            child: AppText(
              text: 'Desconto (R\$)',
              fontSize: 15,
              fontWeight: AppFontsWeight.semiBold,
              color: AppColors.darkMocha240,
            ),
          ),
          SizedBox(
            width: 120,
            child: CustomTextField(
              hintText: '0,00',
              controller: controller.descontoController,
              onChanged: controller.atualizarDesconto,
              keyboardType: TextInputType.number,
              inputFormatters: [MoedaInputFormatter()],
              height: 44,
              fillColor: Colors.white,
              fontSize: 15,
              fontWeight: AppFontsWeight.regular,
              borderRadius: BorderRadius.circular(10),
              borderColor: destaque
                  ? AppColors.darkMocha420
                  : AppColors.darkMocha140,
              borderWidth: destaque ? 2 : 1,
              focusBorderColor: AppColors.darkMocha420,
              textColor: AppColors.darkMocha240,
              colorHint: AppColors.darkMocha150,
              cursorColor: AppColors.darkMocha420,
            ),
          ),
        ],
      ),
    );
  }
}
