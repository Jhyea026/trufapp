import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/app_passo_quantidade.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Linha de lista com nome, linha de apoio e o seletor [−] n [+].
/// Usada em Abrir saída, Buscar mais / Devolver parte e no fechamento.
class LinhaProdutoQuantidade extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final bool subtituloAlerta;
  final int valor;
  final int? maximo;
  final ValueChanged<int> onChanged;
  final Widget? rodape;

  const LinhaProdutoQuantidade({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.valor,
    required this.onChanged,
    this.subtituloAlerta = false,
    this.maximo,
    this.rodape,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.lightMocha40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    AppText(
                      text: titulo,
                      fontSize: 15,
                      maxLines: 1,
                      fontWeight: AppFontsWeight.semiBold,
                      color: AppColors.darkMocha240,
                    ),
                    AppText(
                      text: subtitulo,
                      fontSize: 12,
                      fontWeight: subtituloAlerta ? AppFontsWeight.bold : AppFontsWeight.regular,
                      color: subtituloAlerta ? Colors.red.shade700 : AppColors.darkMocha150,
                    ),
                  ],
                ),
              ),
              AppPassoQuantidade(valor: valor, maximo: maximo, onChanged: onChanged),
            ],
          ),
          if (rodape != null) rodape!,
        ],
      ),
    );
  }
}
