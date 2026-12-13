import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

class EtapasIndicador extends StatelessWidget {
  final List<String> etapas;
  final int etapaAtual;

  const EtapasIndicador({
    super.key,
    required this.etapas,
    required this.etapaAtual,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: List.generate(etapas.length, (index) {
        final concluidaOuAtual = index <= etapaAtual;
        final atual = index == etapaAtual;

        return Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: concluidaOuAtual
                      ? AppColors.darkMocha420
                      : AppColors.darkMocha140,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              AppText(
                text: '${index + 1}. ${etapas[index]}',
                fontSize: 12,
                maxLines: 1,
                fontWeight: atual
                    ? AppFontsWeight.semiBold
                    : AppFontsWeight.regular,
                color: atual ? AppColors.darkMocha450 : AppColors.darkMocha150,
              ),
            ],
          ),
        );
      }),
    );
  }
}
