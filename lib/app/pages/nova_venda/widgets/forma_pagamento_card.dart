import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Cartão de uma forma de pagamento:
///
///   ┌────────────────────┐
///   │ [ícone] Pix        │   selecionado: fundo creme e borda marrom
///   │         Recebe na… │   desativado: apagado, não responde ao toque
///   └────────────────────┘
class FormaPagamentoCard extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String subtitulo;
  final bool selecionado;

  /// Falso deixa o cartão apagado e sem resposta ao toque.
  final bool habilitado;

  final VoidCallback onTap;

  const FormaPagamentoCard({
    super.key,
    required this.icone,
    required this.titulo,
    required this.subtitulo,
    required this.selecionado,
    required this.onTap,
    this.habilitado = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: habilitado ? 1 : 0.45,
      child: Material(
        color: selecionado ? AppColors.lightMocha30 : AppColors.lightMocha10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selecionado ? AppColors.darkMocha420 : AppColors.darkMocha140,
            width: selecionado ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: habilitado ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Row(
              spacing: 10,
              children: [
                Icon(icone, size: 24, color: AppColors.darkMocha420),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        text: titulo,
                        fontSize: 16,
                        maxLines: 1,
                        fontWeight: AppFontsWeight.semiBold,
                        color: AppColors.darkMocha240,
                      ),
                      AppText(
                        text: subtitulo,
                        fontSize: 12,
                        maxLines: 1,
                        color: AppColors.darkMocha150,
                      ),
                    ],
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
