import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';

Future<T?> abrirPainel<T>(Widget painel, {double larguraMaxima = 520}) {
  if (Get.width > 600) {
    return Get.dialog<T>(
      Dialog(
        backgroundColor: AppColors.lightMocha10,
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: larguraMaxima,
            maxHeight: Get.height * 0.9,
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: painel,
          ),
        ),
      ),
    );
  }
  return Get.bottomSheet<T>(
    painel,
    isScrollControlled: true,
    backgroundColor: AppColors.lightMocha10,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
  );
}

abstract class PainelAberto {
  /// true quando o painel está aberto como janela (tela larga).
  static bool emJanela(BuildContext context) =>
      MediaQuery.sizeOf(context).width > 600;
}
