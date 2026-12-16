import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Selo de pontos do cliente (opção A1):
///
///   ( ⭐ 9/10 )    antes da meta: claro, borda marrom
///   ( 🎁 12/10 )   na meta: verde, com presente, ainda mostrando os pontos
class SeloPontos extends StatelessWidget {
  /// Ex.: "9/10" ou "9 pts".
  final String texto;

  /// Já alcançou a meta do brinde.
  final bool temBrinde;

  const SeloPontos({super.key, required this.texto, required this.temBrinde});

  static const _verdeFundo = Color(0xFFE3F2E8);
  static const _verdeBorda = Color(0xFF1D9E75);
  static const _verdeTexto = Color(0xFF1D6B3C);

  @override
  Widget build(BuildContext context) {
    final cor = temBrinde ? _verdeTexto : AppColors.darkMocha420;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: temBrinde ? _verdeFundo : AppColors.lightMocha10,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: temBrinde ? _verdeBorda : AppColors.darkMocha450,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(
            temBrinde ? LucideIcons.gift : LucideIcons.star,
            size: 14,
            color: cor,
          ),
          AppText(
            text: texto,
            fontSize: 13,
            fontWeight: AppFontsWeight.semiBold,
            color: cor,
          ),
        ],
      ),
    );
  }
}
