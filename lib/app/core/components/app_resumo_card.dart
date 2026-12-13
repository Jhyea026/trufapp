import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Uma linha do resumo: rótulo à esquerda, valor à direita.
class ResumoLinha {
  final String rotulo;
  final String valor;

  /// Linha em destaque (maior e em negrito), como o "Total".
  final bool destaque;

  /// Cor do valor. Nulo = cor padrão.
  final Color? corValor;

  const ResumoLinha(
    this.rotulo,
    this.valor, {
    this.destaque = false,
    this.corValor,
  });
}

/// Card de resumo em blocos separados por linhas finas:
///
///   Cliente              João Henrique
///   Saindo de          Estabelecimento
///   ──────────────────────────────────
///   2x Trufa                   R$ 5,00
///   ──────────────────────────────────
///   Total                      R$ 7,50
///
/// Cada item de [secoes] é um bloco. Serve para o pagamento, para o
/// comprovante da venda finalizada e para qualquer outro resumo.
class AppResumoCard extends StatelessWidget {
  final List<List<ResumoLinha>> secoes;

  const AppResumoCard({super.key, required this.secoes});

  @override
  Widget build(BuildContext context) {
    final blocos = secoes.where((s) => s.isNotEmpty).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightMocha30,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkMocha450),
      ),
      child: Column(
        children: [
          for (var i = 0; i < blocos.length; i++) ...[
            if (i > 0)
              const Divider(height: 20, color: AppColors.lightMocha40),
            Column(
              spacing: 8,
              children: blocos[i].map(_linha).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _linha(ResumoLinha linha) {
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: AppText(
            text: linha.rotulo,
            fontSize: linha.destaque ? 16 : 14,
            maxLines: 2,
            fontWeight:
                linha.destaque ? AppFontsWeight.bold : AppFontsWeight.regular,
            color: linha.destaque
                ? AppColors.darkMocha240
                : AppColors.darkMocha150,
          ),
        ),
        AppText(
          text: linha.valor,
          fontSize: linha.destaque ? 18 : 14,
          fontWeight:
              linha.destaque ? AppFontsWeight.bold : AppFontsWeight.semiBold,
          color: linha.corValor ?? AppColors.darkMocha240,
        ),
      ],
    );
  }
}
