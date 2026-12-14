import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';

/// Etiqueta pequena com o local de onde a venda saiu:
///
///   [▓ Estab. ▓]   Estabelecimento: preenchida
///   [  Mão     ]   Na mão: só com contorno
///
/// [apagada] deixa em cinza (usada nas vendas canceladas).
class EtiquetaLocal extends StatelessWidget {
  final LocalVenda local;
  final bool apagada;

  const EtiquetaLocal({super.key, required this.local, this.apagada = false});

  @override
  Widget build(BuildContext context) {
    final mao = local == LocalVenda.mao;
    final cor = apagada ? AppColors.darkMocha140 : AppColors.darkMocha420;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: mao ? Colors.transparent : cor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          Icon(
            mao ? LucideIcons.hand : LucideIcons.store,
            size: 11,
            color: mao ? cor : AppColors.lightMocha10,
          ),
          AppText(
            text: mao ? 'Mão' : 'Estab.',
            fontSize: 11,
            fontWeight: AppFontsWeight.semiBold,
            color: mao ? cor : AppColors.lightMocha10,
          ),
        ],
      ),
    );
  }
}
