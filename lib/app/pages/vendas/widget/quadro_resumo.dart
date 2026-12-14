import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/vendas/models/resumo_vendas.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Os três quadros do topo da tela de Vendas:
///
///   [ Vendido  ] [ Recebido ] [ A receber ]
///   [ R$ 87,50 ] [ R$ 84,10 ] [ R$ 32,00  ]
///   [ 12 vendas] [ líquido  ] [ 3 fiados  ]
///      🏪 Estab. R$ 60,00 · ✋ Mão R$ 27,50     ← se [mostrarDivisao]
class QuadroResumo extends StatelessWidget {
  final ResumoVendas resumo;

  /// Linha com a divisão entre Estabelecimento e Mão. Só com o modo mão
  /// ligado e o local em "Todos".
  final bool mostrarDivisao;

  const QuadroResumo({
    super.key,
    required this.resumo,
    this.mostrarDivisao = false,
  });

  @override
  Widget build(BuildContext context) {
    final f = Moeda.formatar;

    return Column(
      spacing: 6,
      children: [
        Row(
          spacing: 6,
          children: [
            _Quadro(
              titulo: 'Vendido',
              valor: f(resumo.vendidoTotal),
              rodape: resumo.vendidoQtd == 1 ? '1 venda' : '${resumo.vendidoQtd} vendas',
              escuro: true,
            ),
            _Quadro(
              titulo: 'Recebido',
              valor: f(resumo.recebido),
              rodape: 'líquido',
              corValor: const Color(0xFF218C4D),
            ),
            _Quadro(
              titulo: 'A receber',
              valor: f(resumo.aReceberTotal),
              rodape: resumo.aReceberQtd == 1 ? '1 fiado' : '${resumo.aReceberQtd} fiados',
              corValor: const Color(0xFFC76105),
              corBorda: const Color(0xFFC76105),
            ),
          ],
        ),
        if (mostrarDivisao)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              const Icon(LucideIcons.store, size: 13, color: AppColors.darkMocha150),
              AppText(
                text: 'Estab. ${f(resumo.vendidoEstabelecimento)}',
                fontSize: 12,
                color: AppColors.darkMocha150,
              ),
              const AppText(text: '  ·  ', fontSize: 12, color: AppColors.darkMocha150),
              const Icon(LucideIcons.hand, size: 13, color: AppColors.darkMocha150),
              AppText(
                text: 'Mão ${f(resumo.vendidoMao)}',
                fontSize: 12,
                color: AppColors.darkMocha150,
              ),
            ],
          ),
      ],
    );
  }
}

class _Quadro extends StatelessWidget {
  final String titulo;
  final String valor;
  final String rodape;
  final bool escuro;
  final Color? corValor;
  final Color? corBorda;

  const _Quadro({
    required this.titulo,
    required this.valor,
    required this.rodape,
    this.escuro = false,
    this.corValor,
    this.corBorda,
  });

  @override
  Widget build(BuildContext context) {
    final corTexto = escuro ? AppColors.lightMocha30 : AppColors.darkMocha240;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
        decoration: BoxDecoration(
          color: escuro ? AppColors.darkMocha460 : AppColors.lightMocha30,
          borderRadius: BorderRadius.circular(12),
          border: escuro
              ? null
              : Border.all(
                  color: corBorda ?? AppColors.darkMocha450,
                  width: corBorda == null ? 1 : 1.5,
                ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 1,
          children: [
            AppText(text: titulo, fontSize: 12, color: corTexto),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AppText(
                text: valor,
                fontSize: 17,
                fontWeight: AppFontsWeight.bold,
                color: escuro ? AppColors.lightMocha10 : (corValor ?? corTexto),
              ),
            ),
            AppText(
              text: rodape,
              fontSize: 11,
              color: escuro ? AppColors.lightMocha30 : AppColors.darkMocha150,
            ),
          ],
        ),
      ),
    );
  }
}
