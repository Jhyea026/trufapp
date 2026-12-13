import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/app_quantidade_seletor.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

class ProdutoVendaLinha extends StatelessWidget {
  final String nome;
  final String preco;
  final int disponivel;
  final int quantidade;

  /// Foto do produto. Nulo mostra um quadrado com ícone no lugar.
  final Widget? imagem;

  final VoidCallback onAdicionar;
  final VoidCallback onRemover;

  const ProdutoVendaLinha({
    super.key,
    required this.nome,
    required this.preco,
    required this.disponivel,
    required this.quantidade,
    required this.onAdicionar,
    required this.onRemover,
    this.imagem,
  });

  bool get _esgotado => disponivel <= 0;

  /// Ainda dá para adicionar mais uma unidade?
  bool get _podeAdicionar => quantidade < disponivel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        spacing: 12,
        children: [
          Opacity(
            opacity: _esgotado ? 0.5 : 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 56,
                height: 56,
                child: imagem ?? _imagemPadrao(),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                AppText(
                  text: nome,
                  fontSize: 16,
                  maxLines: 2,
                  fontWeight: AppFontsWeight.semiBold,
                  color: _esgotado
                      ? AppColors.darkMocha150
                      : AppColors.darkMocha240,
                ),
                Row(
                  spacing: 8,
                  children: [
                    AppText(
                      text: preco,
                      fontSize: 14,
                      fontWeight: AppFontsWeight.semiBold,
                      color: _esgotado
                          ? AppColors.darkMocha150
                          : AppColors.darkMocha420,
                    ),
                    AppText(
                      text: _esgotado ? 'Esgotado' : '$disponivel disponíveis',
                      fontSize: 13,
                      fontWeight: _esgotado
                          ? AppFontsWeight.semiBold
                          : AppFontsWeight.regular,
                      color: _esgotado
                          ? AppColors.accentsOrange
                          : AppColors.darkMocha150,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!_esgotado)
            AppQuantidadeSeletor(
              quantidade: quantidade,
              onAdicionar: _podeAdicionar ? onAdicionar : null,
              onRemover: onRemover,
            ),
        ],
      ),
    );
  }

  Widget _imagemPadrao() {
    return Container(
      color: AppColors.lightMocha30,
      child: const Icon(
        LucideIcons.cookie,
        color: AppColors.darkMocha410,
        size: 24,
      ),
    );
  }
}
