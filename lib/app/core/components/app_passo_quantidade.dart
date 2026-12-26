import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Seletor pequeno de quantidade para linhas de lista:
///
///   [−]  6  [+]
///
/// [maximo] limita o "+" (ex.: o que tem no estoque). Com [maximo] 0 o
/// seletor fica apagado.
class AppPassoQuantidade extends StatelessWidget {
  final int valor;
  final int? maximo;
  final ValueChanged<int> onChanged;

  const AppPassoQuantidade({
    super.key,
    required this.valor,
    required this.onChanged,
    this.maximo,
  });

  @override
  Widget build(BuildContext context) {
    final podeMenos = valor > 0;
    final podeMais = maximo == null || valor < maximo!;
    final apagado = maximo == 0;

    Widget botao(IconData icone, bool ativo, VoidCallback acao) => Material(
          color: AppColors.lightMocha10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: ativo ? AppColors.darkMocha420 : AppColors.darkMocha450,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: ativo ? acao : null,
            child: SizedBox(
              width: 32,
              height: 32,
              child: Icon(
                icone,
                size: 18,
                color: ativo ? AppColors.darkMocha420 : AppColors.darkMocha450,
              ),
            ),
          ),
        );

    return Opacity(
      opacity: apagado ? 0.4 : 1,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          botao(Icons.remove, podeMenos, () => onChanged(valor - 1)),
          SizedBox(
            width: 34,
            child: Center(
              child: AppText(
                text: '$valor',
                fontSize: 16,
                fontWeight: AppFontsWeight.bold,
                color: AppColors.darkMocha240,
              ),
            ),
          ),
          botao(Icons.add, podeMais, () => onChanged(valor + 1)),
        ],
      ),
    );
  }
}
