import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';

/// Janela no meio da tela (versão desktop dos painéis que sobem de baixo).
///
/// - Largura: até [largura] (padrão 560 px), nunca maior que a tela.
/// - Altura: do tamanho do conteúdo, até [altura] (padrão 90% da tela);
///   passou disso, o conteúdo rola.
/// - [mostrarBotaoFechar]: X próprio da janela. Padrão desligado, porque os
///   painéis (Novo cliente, Novo produto...) já têm o X deles no cabeçalho;
///   ligue só para um painel que não tenha como fechar.
class CardModal extends StatelessWidget {
  final Widget filho;
  final double? altura;
  final double? largura;
  final bool mostrarBotaoFechar;

  const CardModal({
    super.key,
    required this.filho,
    this.altura,
    this.largura,
    this.mostrarBotaoFechar = false,
  });

  @override
  Widget build(BuildContext context) {
    final tela = MediaQuery.sizeOf(context);

    return Dialog(
      backgroundColor: AppColors.lightMocha10,
      insetPadding: const EdgeInsets.all(24),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: largura ?? 560,
          maxHeight: altura ?? tela.height * 0.9,
        ),
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(top: 16),
              child: filho,
            ),
            if (mostrarBotaoFechar)
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  tooltip: 'Fechar',
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close, color: AppColors.darkMocha240),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
