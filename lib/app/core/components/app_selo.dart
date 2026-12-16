import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Selo pequeno de texto, com fundo claro e cantos arredondados:
///   [#37]   [Ap 302]
///
/// Era o selo do número da venda (card de Vendas); virou componente
/// para ser usado também no apartamento do cliente.
class AppSelo extends StatelessWidget {
  final String texto;

  /// Texto mais claro (ex.: venda cancelada).
  final bool apagado;

  const AppSelo({super.key, required this.texto, this.apagado = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.lightMocha40,
        borderRadius: BorderRadius.circular(6),
      ),
      child: AppText(
        text: texto,
        fontSize: 12,
        maxLines: 1,
        fontWeight: AppFontsWeight.semiBold,
        color: apagado ? AppColors.darkMocha150 : AppColors.darkMocha420,
      ),
    );
  }
}
