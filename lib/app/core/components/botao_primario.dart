import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Botão marrom principal do app ("Continuar", "Finalizar", "Nova venda"...).
///
/// - [onPressed] nulo deixa o botão desativado (fica cinza e não responde).
/// - [expandir] verdadeiro faz o botão ocupar toda a largura disponível.
/// - [carregando] verdadeiro mostra uma bolinha girando no lugar do texto
///   e ignora toques, mantendo a cor marrom (não parece desativado).
class BotaoPrimario extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final bool expandir;
  final bool carregando;

  const BotaoPrimario({
    super.key,
    required this.texto,
    required this.onPressed,
    this.expandir = false,
    this.carregando = false,
  });

  @override
  Widget build(BuildContext context) {
    final ativo = onPressed != null || carregando;

    return SizedBox(
      height: 54,
      width: expandir ? double.infinity : null,
      child: Material(
        color: ativo ? AppColors.darkMocha420 : AppColors.darkMocha140,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: carregando ? null : onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Center(
              widthFactor: 1,
              child: carregando
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.lightMocha10,
                      ),
                    )
                  : AppText(
                      text: texto,
                      fontSize: 18,
                      fontWeight: AppFontsWeight.semiBold,
                      color: AppColors.lightMocha10,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
