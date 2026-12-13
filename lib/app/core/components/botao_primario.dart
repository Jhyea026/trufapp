import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

class BotaoPrimario extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final bool expandir;

  const BotaoPrimario({
    super.key,
    required this.texto,
    required this.onPressed,
    this.expandir = false,
  });

  @override
  Widget build(BuildContext context) {
    final ativo = onPressed != null;

    return SizedBox(
      height: 54,
      width: expandir ? double.infinity : null,
      child: Material(
        color: ativo ? AppColors.darkMocha420 : AppColors.darkMocha140,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Center(
              widthFactor: 1,
              child: AppText(
                text: texto,
                fontSize: 18,
                fontWeight: AppFontsWeight.semiBold,
                color: AppColors.lightMocha10,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
