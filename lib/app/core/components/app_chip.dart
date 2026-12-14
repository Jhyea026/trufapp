import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Um chip sozinho, em formato de pílula.
///
///   ( Trufas )     ← não selecionado: fundo claro com borda
///   (▓Trufas▓)     ← selecionado: fundo marrom, texto branco
///
/// Serve para categorias, filtros de vendas ("Hoje", "Pendentes"),
/// filtros de clientes etc.
class AppChip extends StatelessWidget {
  final String texto;
  final bool selecionado;
  final VoidCallback? onTap;

  /// Ícone opcional antes do texto (ex.: calendário).
  /// Com [texto] vazio, o chip mostra só o ícone.
  final IconData? icone;

  /// Ícone opcional depois do texto (ex.: "x" para limpar).
  final IconData? iconeFinal;

  const AppChip({
    super.key,
    required this.texto,
    required this.selecionado,
    this.onTap,
    this.icone,
    this.iconeFinal,
  });

  @override
  Widget build(BuildContext context) {
    final cor = selecionado ? AppColors.lightMocha10 : AppColors.darkMocha450;

    return Material(
      color: selecionado ? AppColors.darkMocha420 : AppColors.lightMocha10,
      shape: StadiumBorder(
        side: BorderSide(
          color: selecionado ? AppColors.darkMocha420 : AppColors.darkMocha450,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              if (icone != null) Icon(icone, size: 16, color: cor),
              if (texto.isNotEmpty)
                AppText(
                  text: texto,
                  fontSize: 14,
                  maxLines: 1,
                  fontWeight: AppFontsWeight.semiBold,
                  color: cor,
                ),
              if (iconeFinal != null) Icon(iconeFinal, size: 15, color: cor),
            ],
          ),
        ),
      ),
    );
  }
}
