import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Botão secundário: fundo claro, borda e texto marrons.
/// Par do BotaoPrimario, para a ação "menos importante" da tela.
///
///   [  Enviar comprovante  ]
class BotaoSecundario extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final bool expandir;
  final IconData? icone;

  const BotaoSecundario({
    super.key,
    required this.texto,
    required this.onPressed,
    this.expandir = false,
    this.icone,
  });

  @override
  Widget build(BuildContext context) {
    final cor = onPressed != null ? AppColors.darkMocha420 : AppColors.darkMocha140;

    return SizedBox(
      height: 54,
      width: expandir ? double.infinity : null,
      child: Material(
        color: AppColors.lightMocha10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: cor, width: 1.5),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                if (icone != null) Icon(icone, size: 20, color: cor),
                AppText(
                  text: texto,
                  fontSize: 18,
                  fontWeight: AppFontsWeight.semiBold,
                  color: cor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
