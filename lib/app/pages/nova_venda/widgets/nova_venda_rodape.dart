import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';

/// Barra fixa no rodapé da nova venda:
///
///   3 itens
///   R$ 7,50                 [ Continuar ]
///
/// Recebe os textos já prontos. Quem calcula o total e decide o texto
/// do botão é o controller; o widget só exibe.
class NovaVendaRodape extends StatelessWidget {
  final String resumo;
  final String total;
  final String textoAcao;
  final VoidCallback? onAcao;

  /// Mostra o botão carregando (ex.: enquanto salva a venda).
  final bool carregando;

  const NovaVendaRodape({
    super.key,
    required this.resumo,
    required this.total,
    required this.textoAcao,
    required this.onAcao,
    this.carregando = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.lightMocha40)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(
            spacing: 16,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      text: resumo,
                      fontSize: 13,
                      maxLines: 1,
                      color: AppColors.darkMocha150,
                    ),
                    AppText(
                      text: total,
                      fontSize: 24,
                      fontWeight: AppFontsWeight.bold,
                      color: AppColors.darkMocha240,
                    ),
                  ],
                ),
              ),
              BotaoPrimario(
                texto: textoAcao,
                onPressed: onAcao,
                carregando: carregando,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
