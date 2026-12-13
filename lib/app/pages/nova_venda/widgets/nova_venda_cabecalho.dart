import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/etapas_indicador.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

class NovaVendaCabecalho extends StatelessWidget {
  final String titulo;
  final List<String> etapas;
  final int etapaAtual;
  final VoidCallback onVoltar;
  final VoidCallback onFechar;

  const NovaVendaCabecalho({
    super.key,
    this.titulo = 'Nova venda',
    required this.etapas,
    required this.etapaAtual,
    required this.onVoltar,
    required this.onFechar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      child: Column(
        spacing: 12,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onVoltar,
                icon: const Icon(
                  LucideIcons.chevron_left,
                  color: AppColors.darkMocha450,
                  size: 28,
                ),
              ),
              Expanded(
                child: AppText(
                  text: titulo,
                  fontSize: 22,
                  fontWeight: AppFontsWeight.bold,
                  color: AppColors.darkMocha240,
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                onPressed: onFechar,
                icon: const Icon(
                  LucideIcons.x,
                  color: AppColors.darkMocha450,
                  size: 28,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: EtapasIndicador(etapas: etapas, etapaAtual: etapaAtual),
          ),
        ],
      ),
    );
  }
}
