import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/app_chip.dart';
import 'package:trufapp/app/pages/vendas/models/periodo.dart';

/// Fileira de chips de período:
///
///   (Hoje) (Ontem) (7 dias) (Mês) (📅)
///
/// Com datas escolhidas, elas viram o primeiro chip, já marcado:
///   (📅 Sáb, 05/12 ✕) (Hoje) (Ontem) (7 dias) (Mês)
/// O ✕ desse chip volta para "Hoje".
class SeletorPeriodo extends StatelessWidget {
  final Periodo atual;
  final ValueChanged<Periodo> onSelecionar;

  /// Toque no chip do calendário (abre o painel de datas).
  final VoidCallback onAbrirCalendario;

  /// Mostrar o chip "Ontem"? (A tela Início não usa.)
  final bool mostrarOntem;

  /// Espaço nas laterais da fileira.
  final EdgeInsetsGeometry padding;

  const SeletorPeriodo({
    super.key,
    required this.atual,
    required this.onSelecionar,
    required this.onAbrirCalendario,
    this.mostrarOntem = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  @override
  Widget build(BuildContext context) {
    final personalizado = atual.tipo == TipoPeriodo.personalizado;

    Widget chip(String texto, TipoPeriodo tipo, Periodo Function() criar) =>
        AppChip(
          texto: texto,
          selecionado: atual.tipo == tipo,
          onTap: () => onSelecionar(criar()),
        );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        spacing: 8,
        children: [
          if (personalizado)
            AppChip(
              texto: atual.rotulo,
              selecionado: true,
              icone: LucideIcons.calendar,
              iconeFinal: LucideIcons.x,
              // Toque no chip: volta para Hoje (o ✕ está nele).
              onTap: () => onSelecionar(Periodo.hoje()),
            ),
          chip('Hoje', TipoPeriodo.hoje, Periodo.hoje),
          if (mostrarOntem) chip('Ontem', TipoPeriodo.ontem, Periodo.ontem),
          chip('7 dias', TipoPeriodo.seteDias, Periodo.seteDias),
          chip('Mês', TipoPeriodo.mes, Periodo.mes),
          if (!personalizado)
            AppChip(
              texto: '',
              selecionado: false,
              icone: LucideIcons.calendar,
              onTap: onAbrirCalendario,
            ),
        ],
      ),
    );
  }
}
