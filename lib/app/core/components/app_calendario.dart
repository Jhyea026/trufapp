import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/utils/data_hora.dart';

/// Calendário de um mês, com setas para trocar de mês.
///
///   <      Dezembro 2026      >
///   D  S  T  Q  Q  S  S
///         1  2  3  4  5
///   ...
///
/// - Um dia só: [inicio] preenchido e [fim] nulo (ou igual).
/// - Período: [inicio] e [fim] preenchidos, com os dias do meio marcados.
/// - [diasMarcados] ganham um pontinho (ex.: dias com venda).
/// - Dias depois de [ultimoDiaPermitido] ficam apagados.
///
/// Não guarda a seleção: só mostra o que recebe e avisa os toques.
/// Serve para vendas, relatórios, estoque etc.
class AppCalendario extends StatelessWidget {
  final DateTime mes;
  final DateTime? inicio;
  final DateTime? fim;
  final Set<DateTime> diasMarcados;
  final DateTime? ultimoDiaPermitido;
  final ValueChanged<DateTime> onTocarDia;
  final ValueChanged<DateTime> onTrocarMes;

  const AppCalendario({
    super.key,
    required this.mes,
    required this.onTocarDia,
    required this.onTrocarMes,
    this.inicio,
    this.fim,
    this.diasMarcados = const {},
    this.ultimoDiaPermitido,
  });

  static const _meses = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', 'Julho',
    'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
  ];
  static const _letras = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final primeiro = DateTime(mes.year, mes.month);
    final diasNoMes = DateTime(mes.year, mes.month + 1, 0).day;
    // Semana começando no domingo: domingo = 0 ... sábado = 6.
    final vazios = primeiro.weekday % 7;

    final limite = ultimoDiaPermitido == null
        ? null
        : DataHora.soDia(ultimoDiaPermitido!);
    final podeAvancar = limite == null ||
        DateTime(mes.year, mes.month + 1).isBefore(limite.add(const Duration(days: 1)));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => onTrocarMes(DateTime(mes.year, mes.month - 1)),
              icon: const Icon(LucideIcons.chevron_left, color: AppColors.darkMocha450),
            ),
            Expanded(
              child: AppText(
                text: '${_meses[mes.month - 1]} ${mes.year}',
                fontSize: 16,
                fontWeight: AppFontsWeight.semiBold,
                color: AppColors.darkMocha240,
                textAlign: TextAlign.center,
              ),
            ),
            IconButton(
              onPressed: podeAvancar
                  ? () => onTrocarMes(DateTime(mes.year, mes.month + 1))
                  : null,
              icon: Icon(
                LucideIcons.chevron_right,
                color: podeAvancar ? AppColors.darkMocha450 : AppColors.darkMocha140,
              ),
            ),
          ],
        ),
        Row(
          children: [
            for (final letra in _letras)
              Expanded(
                child: AppText(
                  text: letra,
                  fontSize: 12,
                  fontWeight: AppFontsWeight.semiBold,
                  color: AppColors.darkMocha150,
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 2,
          children: [
            for (var i = 0; i < vazios; i++) const SizedBox.shrink(),
            for (var d = 1; d <= diasNoMes; d++)
              _dia(DateTime(mes.year, mes.month, d), limite),
          ],
        ),
      ],
    );
  }

  Widget _dia(DateTime dia, DateTime? limite) {
    final hoje = DataHora.soDia(DateTime.now());
    final bloqueado = limite != null && dia.isAfter(limite);
    final ini = inicio == null ? null : DataHora.soDia(inicio!);
    final f = fim == null ? null : DataHora.soDia(fim!);

    final ehInicio = ini != null && dia == ini;
    final ehFim = f != null && dia == f;
    final noMeio = ini != null && f != null && dia.isAfter(ini) && dia.isBefore(f);
    final selecionado = ehInicio || ehFim;
    final periodo = ini != null && f != null && ini != f;

    // Faixa clara ligando o início ao fim do período.
    BorderRadius? faixa;
    if (periodo && (ehInicio || ehFim || noMeio)) {
      faixa = BorderRadius.horizontal(
        left: ehInicio ? const Radius.circular(20) : Radius.zero,
        right: ehFim ? const Radius.circular(20) : Radius.zero,
      );
    }

    final corTexto = bloqueado
        ? AppColors.darkMocha140
        : selecionado
            ? AppColors.lightMocha10
            : AppColors.darkMocha240;

    return GestureDetector(
      onTap: bloqueado ? null : () => onTocarDia(dia),
      child: Container(
        decoration: faixa == null
            ? null
            : BoxDecoration(color: AppColors.lightMocha40, borderRadius: faixa),
        alignment: Alignment.center,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selecionado ? AppColors.darkMocha420 : null,
            border: dia == hoje && !selecionado
                ? Border.all(color: AppColors.darkMocha420, width: 1.5)
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AppText(
                text: '${dia.day}',
                fontSize: 14,
                fontWeight:
                    selecionado ? AppFontsWeight.bold : AppFontsWeight.regular,
                color: corTexto,
              ),
              if (diasMarcados.contains(dia) && !bloqueado)
                Positioned(
                  bottom: 3,
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selecionado
                          ? AppColors.lightMocha10
                          : AppColors.accentsOrange,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
