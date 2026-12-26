import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Tabela simples: Produto à esquerda e colunas numéricas à direita.
/// Usada na saída em andamento e no acerto.
class TabelaSaida extends StatelessWidget {
  final List<String> colunas;
  final List<(String, List<String>)> linhas;
  final bool destacarUltima;

  /// Índices de colunas que ficam em vermelho quando o valor não é "0".
  final Set<int> colunasAlerta;

  const TabelaSaida({
    super.key,
    required this.colunas,
    required this.linhas,
    this.destacarUltima = false,
    this.colunasAlerta = const {},
  });

  @override
  Widget build(BuildContext context) {
    Widget celula(String t, {bool cabecalho = false, bool forte = false, Color? cor}) => SizedBox(
          width: 52,
          child: AppText(
            text: t,
            fontSize: cabecalho ? 12 : 14,
            textAlign: TextAlign.end,
            fontWeight: forte ? AppFontsWeight.bold : AppFontsWeight.regular,
            color: cor ?? (cabecalho ? AppColors.darkMocha150 : AppColors.darkMocha240),
          ),
        );

    Widget linha(String nome, List<Widget> celulas, {bool cabecalho = false}) => Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.lightMocha40)),
          ),
          child: Row(
            children: [
              Expanded(
                child: AppText(
                  text: nome,
                  fontSize: cabecalho ? 12 : 14,
                  maxLines: 2,
                  color: cabecalho ? AppColors.darkMocha150 : AppColors.darkMocha240,
                ),
              ),
              ...celulas,
            ],
          ),
        );

    if (linhas.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: AppEstadoLista.vazio(mensagem: 'Nada na mão'),
      );
    }

    return Column(
      children: [
        linha('Produto', [for (final c in colunas) celula(c, cabecalho: true)], cabecalho: true),
        for (final l in linhas)
          linha(l.$1, [
            for (var i = 0; i < l.$2.length; i++)
              celula(
                l.$2[i],
                forte: destacarUltima && i == l.$2.length - 1,
                cor: colunasAlerta.contains(i) && l.$2[i] != '0' ? Colors.red.shade700 : null,
              ),
          ]),
      ],
    );
  }
}
