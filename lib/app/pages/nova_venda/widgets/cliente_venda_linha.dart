import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/app_barra_progresso.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/selo_unidade.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Uma linha da lista de clientes da nova venda.
///
///   (JH)  [Ap 302] João Henrique              (✓)
///         (99) 9 9999-9999
///         ▓▓▓▓▓░  9/15 pontos  [Brinde]
///
/// Também é usada para "Venda sem cliente": sem [iniciais] mostra um
/// ícone de pessoa, e sem [pontos] esconde a barra.
class ClienteVendaLinha extends StatelessWidget {
  final String titulo;
  final String subtitulo;

  /// Apartamento, mostrado num selo antes do título. Opcional.
  final String? unidade;

  /// Iniciais no círculo. Nulo mostra o ícone de pessoa.
  final String? iniciais;

  /// Pontos do cliente e meta para o brinde. Nulos escondem a barra.
  final int? pontos;
  final int? metaPontos;

  final bool temBrinde;
  final bool selecionado;
  final VoidCallback onTap;

  const ClienteVendaLinha({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.selecionado,
    required this.onTap,
    this.iniciais,
    this.unidade,
    this.pontos,
    this.metaPontos,
    this.temBrinde = false,
  });

  @override
  Widget build(BuildContext context) {
    final mostrarPontos = pontos != null && metaPontos != null;

    return Material(
      color: selecionado ? AppColors.lightMocha30 : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              _Avatar(iniciais: iniciais),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Row(
                      children: [
                        SeloUnidade(unidade: unidade),
                        Flexible(
                          child: AppText(
                            text: titulo,
                            fontSize: 16,
                            maxLines: 1,
                            fontWeight: AppFontsWeight.semiBold,
                            color: AppColors.darkMocha240,
                          ),
                        ),
                      ],
                    ),
                    AppText(
                      text: subtitulo,
                      fontSize: 13,
                      maxLines: 1,
                      color: AppColors.darkMocha150,
                    ),
                    if (mostrarPontos)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Row(
                          spacing: 8,
                          children: [
                            AppBarraProgresso(
                              valor: pontos!,
                              maximo: metaPontos!,
                            ),
                            AppText(
                              text: '$pontos/$metaPontos pontos',
                              fontSize: 12,
                              fontWeight: AppFontsWeight.semiBold,
                              color: AppColors.darkMocha420,
                            ),
                            if (temBrinde) const _SeloBrinde(),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              _Marcador(selecionado: selecionado),
            ],
          ),
        ),
      ),
    );
  }
}

/// Círculo com as iniciais, ou com o ícone de pessoa.
class _Avatar extends StatelessWidget {
  final String? iniciais;

  const _Avatar({required this.iniciais});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: iniciais == null ? AppColors.lightMocha40 : AppColors.darkMocha410,
      ),
      child: iniciais == null
          ? const Icon(LucideIcons.user, size: 22, color: AppColors.darkMocha420)
          : AppText(
              text: iniciais!,
              fontSize: 15,
              fontWeight: AppFontsWeight.bold,
              color: AppColors.lightMocha10,
            ),
    );
  }
}

/// Bolinha de seleção à direita: vazia ou marrom com check.
class _Marcador extends StatelessWidget {
  final bool selecionado;

  const _Marcador({required this.selecionado});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selecionado ? AppColors.darkMocha420 : Colors.transparent,
        border: selecionado
            ? null
            : Border.all(color: AppColors.darkMocha450, width: 1.5),
      ),
      child: selecionado
          ? const Icon(LucideIcons.check, size: 16, color: AppColors.lightMocha10)
          : null,
    );
  }
}

/// Etiqueta "Brinde" para quem já pode resgatar.
class _SeloBrinde extends StatelessWidget {
  const _SeloBrinde();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.lightMocha40,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(LucideIcons.gift, size: 12, color: AppColors.darkMocha430),
          AppText(
            text: 'Brinde',
            fontSize: 11,
            fontWeight: AppFontsWeight.semiBold,
            color: AppColors.darkMocha430,
          ),
        ],
      ),
    );
  }
}
