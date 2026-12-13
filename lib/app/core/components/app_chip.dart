import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

class AppChip extends StatelessWidget {
  final String texto;
  final bool selecionado;
  final VoidCallback? onTap;

  const AppChip({
    super.key,
    required this.texto,
    required this.selecionado,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
          child: AppText(
            text: texto,
            fontSize: 14,
            maxLines: 1,
            fontWeight: AppFontsWeight.semiBold,
            color: selecionado
                ? AppColors.lightMocha10
                : AppColors.darkMocha450,
          ),
        ),
      ),
    );
  }
}
