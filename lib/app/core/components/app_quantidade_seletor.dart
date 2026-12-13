import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

class AppQuantidadeSeletor extends StatelessWidget {
  final int quantidade;
  final VoidCallback? onAdicionar;
  final VoidCallback? onRemover;

  const AppQuantidadeSeletor({
    super.key,
    required this.quantidade,
    required this.onAdicionar,
    required this.onRemover,
  });

  @override
  Widget build(BuildContext context) {
    final botaoMais = _BotaoRedondo(
      icone: LucideIcons.plus,
      preenchido: true,
      onTap: onAdicionar,
    );

    if (quantidade <= 0) return botaoMais;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        _BotaoRedondo(
          icone: LucideIcons.minus,
          preenchido: false,
          onTap: onRemover,
        ),
        SizedBox(
          width: 24,
          child: AppText(
            text: '$quantidade',
            fontSize: 16,
            fontWeight: AppFontsWeight.bold,
            color: AppColors.darkMocha240,
            textAlign: TextAlign.center,
          ),
        ),
        botaoMais,
      ],
    );
  }
}

/// Botão redondo de 36: marrom preenchido ("+") ou só com borda ("−").
/// É privado (começa com _) porque só o seletor usa.
class _BotaoRedondo extends StatelessWidget {
  final IconData icone;
  final bool preenchido;
  final VoidCallback? onTap;

  const _BotaoRedondo({
    required this.icone,
    required this.preenchido,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ativo = onTap != null;
    final cor = ativo ? AppColors.darkMocha420 : AppColors.darkMocha140;

    return Material(
      color: preenchido ? cor : Colors.transparent,
      shape: CircleBorder(side: BorderSide(color: cor, width: 1.5)),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icone,
            size: 18,
            color: preenchido ? AppColors.lightMocha10 : cor,
          ),
        ),
      ),
    );
  }
}
