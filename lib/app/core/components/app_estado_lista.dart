import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';

class AppEstadoLista extends StatelessWidget {
  final String? mensagem;
  final VoidCallback? onTentarDeNovo;
  final bool _carregando;

  const AppEstadoLista.carregando({super.key})
    : mensagem = null,
      onTentarDeNovo = null,
      _carregando = true;

  const AppEstadoLista.erro({
    super.key,
    required String this.mensagem,
    required VoidCallback this.onTentarDeNovo,
  }) : _carregando = false;

  const AppEstadoLista.vazio({super.key, required String this.mensagem})
    : onTentarDeNovo = null,
      _carregando = false;

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(color: AppColors.darkMocha420),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            AppText(
              text: mensagem ?? '',
              fontSize: 15,
              color: AppColors.darkMocha150,
              textAlign: TextAlign.center,
            ),
            if (onTentarDeNovo != null)
              BotaoPrimario(texto: 'Tentar de novo', onPressed: onTentarDeNovo),
          ],
        ),
      ),
    );
  }
}
