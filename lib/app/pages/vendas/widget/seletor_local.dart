import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';

/// Seletor de local, em três partes:
///
///   [ Todos | 🏪 Estab. | ✋ Mão ]
///
/// Só deve aparecer com o modo mão ligado (sem ele, a tela já mostra
/// apenas o Estabelecimento).
class SeletorLocal extends StatelessWidget {
  /// Nulo = Todos.
  final LocalVenda? atual;
  final ValueChanged<LocalVenda?> onSelecionar;

  const SeletorLocal({
    super.key,
    required this.atual,
    required this.onSelecionar,
  });

  @override
  Widget build(BuildContext context) {
    Widget opcao(String texto, IconData? icone, LocalVenda? valor) {
      final ativo = atual == valor;
      final cor = ativo ? AppColors.lightMocha10 : AppColors.darkMocha420;
      return Expanded(
        child: GestureDetector(
          onTap: () => onSelecionar(valor),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: ativo ? AppColors.darkMocha420 : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                if (icone != null) Icon(icone, size: 15, color: cor),
                AppText(
                  text: texto,
                  fontSize: 13,
                  fontWeight: AppFontsWeight.semiBold,
                  color: cor,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.lightMocha30,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 3,
        children: [
          opcao('Todos', null, null),
          opcao('Estab.', LucideIcons.store, LocalVenda.estabelecimento),
          opcao('Mão', LucideIcons.hand, LocalVenda.mao),
        ],
      ),
    );
  }
}
